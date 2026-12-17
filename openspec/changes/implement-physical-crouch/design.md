# Design

## Context

Ver `proposal.md` para motivação e `specs/player-crouch/spec.md` para os requisitos.

O protagonista é um `CharacterBody3D` com colisor `BoxShape3D` de `0,6 × 1,2 × 0,6`, centralizado na origem do corpo. Com o corpo apoiado em piso em `y = 0`, a origem fica em `y = 0,6`, os pés em `y = 0` e o topo em `y = 1,2`. O sprite 2D tem 0,6 × 1,2 e também é centralizado na origem, portanto seus pés coincidem com os pés físicos.

O estado lógico `CROUCH` já existe, reduz a velocidade para 2,0 unidades/s e tem prioridade sobre corrida e caminhada, mas não altera o colisor. A esquiva continua com as regras da LOC-001, a ausência de invulnerabilidade da LOC-003 e o cooldown da LOC-004.

A física usa Jolt no Godot 4.6.2. A solução deve preservar o nó `CollisionShape3D` e o `BoxShape3D` em pé exigidos pelo validador do protótipo.

## Goals / Non-Goals

**Goals:**

- Reduzir fisicamente a altura durante o agachamento, mantendo largura e profundidade.
- Preservar os pés e o contato com o solo, sem teletransporte.
- Permitir passagem sob vãos livres baixos e bloquear a passagem em pé.
- Impedir levantamento sem espaço, sem sobreposição ou atravessamento.
- Manter velocidade, prioridade, rampas, esquiva e cooldown já aprovados.
- Manter instâncias independentes e evitar mutação de recursos compartilhados.
- Tornar a postura física observável no painel F3.
- Cobrir o comportamento com testes GUT e uma extensão mínima da arena.

**Non-Goals:**

- Implementar pulo, escalada, stamina ou invulnerabilidade.
- Criar animação ou arte final de agachamento.
- Alterar o sistema visual, o renderizador ou a câmera.
- Alterar velocidades, gravidade, recuperação ou cooldown.
- Criar uma nova arena independente.
- Definir valores definitivos de balanceamento antes de aprovação.
- Alterar as regras da LOC-001, LOC-003 ou LOC-004.

## Requisitos já aprovados

- LOC-002 reduz a velocidade de agachamento para 2,0 unidades/s e deve reduzir fisicamente a altura.
- Prioridade de estados: esquiva > agachamento > corrida > caminhada > parado.
- Esquiva inicia apenas no chão, com recuperação, cooldown e sem invulnerabilidade.
- Caso H: esquiva iniciada no chão continua ao atravessar uma borda; não há nova esquiva aérea.
- Não há pulo.
- A posição dos pés deve ser preservada durante a transição de postura.
- A falta de espaço acima não pode causar atravessamento, sobreposição indevida ou deslocamento artificial.

## Recomendações técnicas (não aprovadas)

Estas recomendações são propostas para discussão; não devem ser tratadas como decisões aprovadas.

### Um único CollisionShape3D com dois BoxShape3D

Manter o nó `CollisionShape3D` existente, com escala unitária, e alternar entre dois recursos `BoxShape3D` pré-construídos:

- Postura normal: `size = Vector3(0.6, 1.2, 0.6)`, posição local `(0, 0, 0)`.
- Postura agachada: `size = Vector3(0.6, 0.9, 0.6)`, posição local `(0, -0.15, 0)`.

O fundo do colisor agachado fica em `-0.15 - 0.45 = -0.6`, igual ao fundo da postura normal. Os pés permanecem ancorados e o topo desce de `+0.6` para `+0.3`.

Alternativas:

- **Dois nós `CollisionShape3D` com `disabled` alternado:** exigiria `set_deferred()` conforme a documentação da Godot, introduzindo atraso de um quadro e risco de sobreposição transitória. Não recomendado.
- **Escalar o nó do colisor:** escala não uniforme em formas de colisão é desaconselhada e pode distorcer a física. Não recomendado.
- **Cápsula ou cilindro:** mudaria o perfil de colisão, a passagem sob obstáculos e o comportamento em rampas sem necessidade. Não recomendado.
- **Mutar o `BoxShape3D` compartilhado:** o recurso embutido na cena pode ser compartilhado entre instâncias; alterar `size` afetaria todas. Não recomendado.

### Recursos independentes por instância

Os dois `BoxShape3D` são recursos embutidos e podem ser compartilhados entre instâncias do `Player.tscn`. A troca de referência em `CollisionShape3D.shape` não muta o recurso, portanto é segura. Ainda assim, para impedir usos futuros incorretos:

- marcar os dois recursos com `resource_local_to_scene = true`; ou
- duplicar os recursos em `_ready()` e manter referências próprias por instância.

Não mutar `size` nem vértices de recursos compartilhados. Testar duas instâncias simultâneas.

### Verificação de espaço com consulta física

Antes de voltar à postura normal, consultar o espaço livre acima da postura agachada com `PhysicsDirectSpaceState3D.intersect_shape`, usando um `PhysicsShapeQueryParameters3D` reutilizado e um `BoxShape3D` de sonda reutilizado.

- Sonda: `Vector3(0.6, standing_height - crouch_height, 0.6)`; com 1,2 e 0,9, altura `0,3`.
- Centro da sonda: origem do corpo + `crouch_height / 2` no eixo vertical local; com 0,9, `+0,45`.
- A sonda cobre exatamente de `+0,3` a `+0,6`, o espaço que o colisor em pé ocuparia além do agachado.
- `collision_mask` igual ao do corpo, `collide_with_bodies = true`, `collide_with_areas = false`, `exclude = [get_rid()]`.
- Resultado vazio significa espaço livre; qualquer resultado significa bloqueado.

A consulta só é necessária ao tentar levantar ou enquanto a postura estiver forçada e o agachamento não estiver pressionado. Não consultar a cada quadro quando o agachamento estiver pressionado. Se necessário, limitar a consulta a quadros com deslocamento horizontal ou a um intervalo curto; evitar alocações por quadro.

Alternativas:

- **Raycast único:** pode não detectar cantos, saliências ou tetos largos. Não recomendado.
- **`ShapeCast3D`:** adiciona nó e atualização contínua; a consulta pontual é suficiente. Não recomendado.
- **`test_move`:** testa movimento, não sobreposição estática no espaço acima. Não recomendado.
- **Consulta por `intersect_shape`:** nativa, adequada para sobreposição e disponível no Jolt. Recomendada.

### Transição no mesmo quadro de física

Trocar `shape` e `position` do `CollisionShape3D` no mesmo método, antes de `move_and_slide`, e validar o resultado no Jolt. A ordem recomendada é ajustar primeiro a posição local e depois a forma, para evitar que a forma em pé fique temporariamente deslocada para baixo; ainda assim, a atomicidade real deve ser comprovada por teste de runtime.

Se o Jolt apresentar sobreposição transitória, as alternativas são:

- manter a posição do nó fixa e usar formas com centro embutido (por exemplo, `ConvexPolygonShape3D` com vértices ancorados nos pés);
- usar dois nós com `disabled` via `set_deferred()` e aceitar um quadro de transição, desde que não haja sobreposição;
- manter a forma em pé até o fim do quadro e aplicar a troca no início do quadro seguinte, com bloqueio de movimento nesse intervalo.

Nenhuma dessas alternativas deve ser adotada sem teste e aprovação.

### Estado físico observável

Adicionar ao `Player` indicadores somente leitura, por exemplo:

- `is_physically_crouched: bool`
- `is_forced_crouched: bool`
- `get_collider_height() -> float`

O painel F3 deve exibir a altura física, a postura física e o estado forçado. Isso permite distinguir estado lógico, postura física e animação durante a validação manual.

## Decisões aprovadas (A–H)

Valores aprovados pelo usuário na tarefa 007.5 (2026-12-16). Os valores abaixo são decisões aprovadas, não sugestões.

| Decisão | Valor aprovado | Interpretação documentada |
|---|---|---|
| A | 0.9 m | Altura física do colisor agachado = 0,9 m (largura/profundidade 0,6). Valor provisório configurável por `@export`, sujeito a balanceamento manual. |
| B | instant | Transição de colisor instantânea no mesmo frame de física (sem interpolação). |
| C | stay | Ao soltar Ctrl sob obstáculo baixo, permanecer fisicamente agachado enquanto não houver espaço para levantar (sem overlap/teleporte). |
| D | auto | Ao recuperar espaço suficiente, levantar automaticamente se Ctrl não estiver pressionado; se Ctrl estiver pressionado, permanecer agachado. |
| E | allow | Permitir iniciar esquiva estando agachado, desde que as regras da LOC-001 sejam satisfeitas (no chão, sem timers/cooldown). Não adicionar restrição nova. |
| F | keep | Durante a esquiva, manter a postura física atual (agachado permanece agachado; em pé permanece em pé). Não agachar/levantar automaticamente durante a esquiva. |
| G | keep | Manter a postura física atual durante queda/aterrissagem; sem levantar no ar e sem alterar gravidade. Reavaliar levantamento somente no chão, com espaço livre e sem Ctrl pressionado. |
| H | separate | Manter estado lógico (`movement_state`) separado da postura física. Adicionar indicadores físicos somente leitura (`is_physically_crouched`, `is_forced_crouched`, altura). Em movimento forçado agachado, resolver deslocamento/velocidade/animação como agachado (2,0 u/s) para coerência; F3 mostra ambos. |

### A. Altura física durante o agachamento

**Status:** aprovado (A=0.9 m).

**Alternativas:**

- **0,8 m:** maior folga sob obstáculos, mas maior afastamento do sprite e possível sensação de colisor excessivamente baixo.
- **1,0 m:** menor redução e menos folga; pode não passar sob um vão de 1,0 m com margem segura.
- **0,9 m:** reduz 0,3 m (25% da altura em pé), deixa 0,1 m de folga sob um vão de 1,0 m e mantém proporção razoável com o sprite.

**Consequências:** a altura afeta a folga sob obstáculos, a sensação de escala e a correspondência visual. O valor deve ser validado manualmente e pode ser ajustado depois.

### B. Transição instantânea ou gradual do colisor

**Status:** aprovado (B=instant).

**Recomendação:** transição instantânea no mesmo quadro de física, sem interpolação do colisor.

**Alternativas:**

- **Gradual:** animar a altura ao longo de vários quadros; risco de o colisor crescer antes de haver espaço e causar sobreposição, além de discrepância entre espaço verificado e forma ativa.
- **Instantânea:** mais simples de verificar e segura para a física; a suavização visual pode ser feita depois, sem alterar o colisor.

**Consequências:** a transição instantânea pode ser visualmente abrupta, mas evita falhas de colisão. A suavização visual não faz parte desta alteração.

### C. Comportamento ao soltar Ctrl sob um obstáculo baixo

**Status:** aprovado (C=stay).

**Recomendação:** permanecer fisicamente agachado enquanto não houver espaço para levantar, mesmo com Ctrl liberado. Ao recuperar espaço, levantar automaticamente se Ctrl não estiver pressionado.

**Alternativas:**

- **Tentar levantar e deixar a colisão bloquear:** pode causar sobreposição ou empurrão indesejado.
- **Exigir novo pressionamento de Ctrl para levantar:** evita levantamento automático, mas pode prender o jogador em agachamento sem feedback claro.
- **Permanecer agachado até o jogador sair e pressionar novamente:** previsível, porém menos fluido.

**Consequências:** a recomendação privilegia segurança e fluidez; a alternativa de exigir novo pressionamento precisa de decisão explícita.

### D. Comportamento ao recuperar espaço suficiente para levantar

**Status:** aprovado (D=auto).

**Recomendação:** levantar automaticamente quando Ctrl não estiver pressionado e a consulta de espaço retornar livre. Se Ctrl estiver pressionado, permanecer agachado.

**Alternativas:**

- **Sempre levantar ao recuperar espaço:** ignoraria a intenção de continuar agachado.
- **Só levantar ao soltar Ctrl:** se Ctrl já estiver solto sob o obstáculo, não levantaria ao sair.
- **Exigir comando explícito:** mais controle, menos fluidez.

**Consequências:** o levantamento automático precisa ser testado com entradas rápidas e com o jogador parado sob o obstáculo.

### E. Possibilidade de iniciar esquiva estando agachado

**Status:** aprovado (E=allow).

**Recomendação:** preservar o comportamento atual, que permite iniciar esquiva a partir do agachamento quando as regras da LOC-001 são satisfeitas. Não adicionar restrição nova.

**Alternativas:**

- **Bloquear esquiva enquanto agachado:** alteraria comportamento existente e exigiria mudança explícita nas regras de esquiva.
- **Levantar antes de esquivar:** poderia causar sobreposição sob teto baixo e quebrar a continuidade.
- **Manter a postura agachada durante a esquiva:** recomendado; a esquiva usa o colisor atual.

**Consequências:** a esquiva agachada pode atravessar vãos baixos; a esquiva em pé continua limitada pela colisão. Nenhuma invulnerabilidade é adicionada.

### F. Comportamento ao tentar esquivar sob um obstáculo baixo

**Status:** aprovado (F=keep).

**Recomendação:** a esquiva usa a postura física atual. Se estiver agachado, mantém o colisor agachado durante a fase ativa e a recuperação; se estiver em pé, a colisão existente bloqueia ou desvia o movimento. Não levantar automaticamente nem agachar automaticamente durante a esquiva.

**Alternativas:**

- **Agachar automaticamente ao esquivar sob obstáculo:** mudaria a postura sem comando do jogador e poderia surpreender.
- **Bloquear a esquiva quando houver teto baixo:** exigiria nova regra e consulta adicional.
- **Cancelar a esquiva ao colidir:** alteraria o comportamento atual de colisão.

**Consequências:** a esquiva em pé sob teto baixo pode ser interrompida pela colisão e consumir cooldown, como qualquer colisão atual. Isso deve ser registrado como comportamento existente, não como nova regra.

### G. Agachamento durante queda e aterrissagem

**Status:** aprovado (G=keep).

**Recomendação:** manter a postura física atual durante o ar, sem levantar no meio da queda e sem alterar a gravidade. Ao aterrissar, manter a postura e só levantar quando estiver no chão, Ctrl não estiver pressionado e houver espaço.

**Alternativas:**

- **Levantar automaticamente ao sair do chão:** poderia aumentar o colisor no ar e colidir com tetos ou geometria.
- **Ignorar o agachamento no ar:** mudaria a intenção do jogador e a altura de colisão durante a queda.
- **Agachar automaticamente ao aterrissar:** não solicitado.

**Consequências:** a postura agachada no ar pode afetar a passagem sob geometria; a validação deve cobrir queda de plataforma e aterrissagem.

### H. Correspondência entre estado físico, estado lógico e estado visual

**Status:** aprovado (H=separate).

**Recomendação:** manter `movement_state` como estado lógico/animação e adicionar indicadores separados de postura física (`is_physically_crouched`, `is_forced_crouched`). Enquanto fisicamente agachado e em movimento, o estado lógico deve resolver `CROUCH` para usar velocidade 2,0 e animação `-crouch`; parado, pode permanecer `IDLE` com a flag física ativa. O painel F3 deve mostrar ambos.

**Alternativas:**

- **Forçar `movement_state = CROUCH` sempre que fisicamente agachado:** simplifica a leitura, mas altera o estado de repouso e pode confundir animações e testes existentes.
- **Criar um novo estado lógico `FORCED_CROUCH`:** aumenta o enum e os consumidores; pode ser necessário se o estado forçado precisar ser distinguido sem flags.
- **Manter apenas o estado lógico atual:** não representa a postura forçada e dificulta a validação.

**Consequências:** não existe animação de agachamento; o sprite continuará com 1,2 m e o colisor terá 0,9 m. Não escalar nem recortar a arte. A divergência visual deve ser documentada como limitação até a arte final. A mudança de `_determine_movement_state` e da seleção de velocidade exige aprovação explícita.

## Cenários dependentes de aprovação

Os cenários abaixo não devem ser tratados como requisitos aprovados até que as decisões correspondentes sejam confirmadas:

- Soltar Ctrl sob obstáculo baixo e permanecer agachado (C).
- Levantamento automático ao recuperar espaço (D).
- Esquiva iniciada em postura agachada e continuidade da postura durante a esquiva (E, H).
- Esquiva sob obstáculo baixo sem agachamento automático (F).
- Agachamento no ar e aterrissagem (G).
- Estado lógico `CROUCH` durante agachamento forçado e correspondência visual (H).
- Altura final de 0,9 m e transição instantânea (A, B).

## Riscos / Trade-offs

- **Recurso de colisor compartilhado entre instâncias** → não mutar `size`/vértices; usar `resource_local_to_scene` ou duplicar por instância; testar duas instâncias.
- **Sobreposição transitória ao trocar forma e posição** → trocar ambos no mesmo quadro antes de `move_and_slide`; validar no Jolt; plano alternativo com forma de centro embutido ou dois nós.
- **Levantamento sem espaço** → consulta `intersect_shape` antes de crescer; manter agachado se houver qualquer resultado.
- **Falso negativo da consulta** → usar forma de sonda com a mesma largura/profundidade e máscara do corpo; excluir apenas o próprio RID; testar cantos e tetos largos.
- **Custo por quadro** → consultar somente ao tentar levantar ou quando forçado com Ctrl solto; reutilizar parâmetros e forma; evitar alocações.
- **Divergência visual** → sprite continua em 1,2 m; documentar e expor altura no F3; não alterar arte.
- **Rampas** → manter pés ancorados e testar subida/descida agachada; não usar escala nem formas que mudem o perfil de contato.
- **Esquiva** → preservar LOC-001/003/004; não adicionar invulnerabilidade nem esquiva aérea; testar cooldown e Caso H.
- **Entradas rápidas** → testar alternância Ctrl, corrida e esquiva; evitar estados inconsistentes.
- **Testes headless** → não comprovam aparência, sensação ou F3 visual; prever validação manual.

## Plano de migração

Não há migração de dados, save ou formato persistido. A alteração é local ao protagonista e à cena de teste.

Sequência prevista para a futura implementação, após aprovação:

1. Aprovar as decisões A–H e confirmar a altura inicial.
2. Adicionar os recursos de colisor e a API de postura física ao `Player`.
3. Implementar a consulta de espaço e a transição segura.
4. Integrar a postura ao estado lógico, à velocidade e à esquiva.
5. Expor altura/postura no F3.
6. Estender a arena com um vão livre baixo.
7. Criar os testes GUT e executar a regressão dos quatro validadores.
8. Validar manualmente F3, passagem, levantamento e rampas.

Rollback: reverter os arquivos da alteração; não há dados a migrar. Os recursos de cena devem permanecer locais à cena para não afetar outras instâncias.

## Open Questions

Nenhuma. Decisões A–H aprovadas pelo usuário (007.5): A=0.9 m, B=instant, C=stay, D=auto, E=allow, F=keep, G=keep, H=separate.
