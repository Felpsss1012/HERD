# 03 — Sistemas (SYSTEMS)

> **Legenda de status:** `CONFIRMADO` · `PROPOSTO` · `PENDENTE` · `IMPLEMENTADO` · `PARCIAL` · `PENDENTE_IMPL`.
> Estado após TAREFA 007.5 (LOC-002): **LOC-001 implementada e validada manualmente**. **LOC-002 (agachamento físico) implementada, validada por testes automatizados e com validação manual aprovada pelo usuário**. Regressão automatizada: **333/333 verificações nos 4 validadores + 14 testes GUT / 200 asserções** (inclui 9 testes LOC-002 / 85 asserções). Sistemas avançados de gameplay continuam **não implementados**.

---

## 1. Sistemas Existentes no Projeto (Implementados)

| Sistema | Arquivo | Origem | Status |
|---|---|---|---|
| Controlador do protagonista (CharacterBody3D, 8 direções, estados IDLE/WALK/RUN/CROUCH/DODGE, sem salto) | `Scripts/player.gd` | TAREFA 002; corrida/agachamento/esquiva TAREFA 003 | `IMPLEMENTADO` |
| Apresentação visual em **oito direções** relativas à câmera, com espelhamento e histerese de 5° | `Scripts/player_visual.gd` | TAREFA 002 (4 dir) → TAREFA 003.1 (8 dir) | `IMPLEMENTADO` |
| Câmera inclinada com acompanhamento suave (única ativa) | `Scripts/follow_camera.gd` | TAREFA 002 | `IMPLEMENTADO` |
| Sprite 2D direcional em 3D (AnimatedSprite3D; 5 spritesheets idle, 4 frames) | `Scenes/Player.tscn` | Pré-existente; estendido TAREFA 002 | `IMPLEMENTADO` — protótipo |
| Cena de teste 3D (chão, sol, ambiente, player) | `Scenes/world_test.tscn` | Pré-existente | `IMPLEMENTADO` — preservada |
| Cadeia de inicialização + geometria de referência + paredes visíveis | `Scenes/core/main.tscn` | TAREFA 001; ampliado TAREFA 002 | `IMPLEMENTADO` |
| Mapa de input (`move_*`, `interact`, `sprint`, `crouch`, `dodge`) | `project.godot` | TAREFA 001; ampliado TAREFA 003 | `IMPLEMENTADO` |
| Painel de diagnóstico F3 (somente debug, somente leitura; inclui postura física LOC-002) | `Scripts/debug/debug_overlay.gd` | TAREFA 003.2; LOC-002 TAREFA 007.5 | `IMPLEMENTADO` |
| Arena de testes de locomoção (rampas, plataforma, borda de queda, F3, CrouchGate) | `Scenes/debug/locomotion_test_arena.tscn` | TAREFA 007.2; LOC-002 TAREFA 007.5 | `IMPLEMENTADO` — infraestrutura de teste |
| Geometria reutilizável de rampa (malha e colisão côncava) | `Scripts/debug/ramp_geometry.gd` | TAREFA 007.2.2 | `IMPLEMENTADO` — infraestrutura de teste |
| Validação automatizada (fundação, protótipo, locomoção, rampas) | `tests/validate_*.gd` | TAREFAS 001/002/003/007.2.2 | `IMPLEMENTADO` |
| Testes comportamentais de integração (GUT 9.6.1) | `tests/gut/` | TAREFA 007.2.2; LOC-002 TAREFA 007.5 | `IMPLEMENTADO` (14 testes, 200 asserções) |

---

## 1.1. Locomoção e Esquiva — Parâmetros Atuais

Valores do protótipo, sujeitos a balanceamento (`@export` em `Scripts/player.gd` / `Scenes/Player.tscn`):

| Parâmetro | Valor |
|---|---:|
| Caminhada (`move_speed`) | 4,0 u/s |
| Corrida (`move_speed × run_speed_multiplier`) | 6,8 u/s |
| Agachamento (`move_speed × crouch_speed_multiplier`) | 2,0 u/s |
| Distância nominal da esquiva | 3,0 unidades |
| Duração ativa da esquiva | 0,35 s |
| Recuperação | 0,20 s |
| Cooldown após fase ativa (inclui recuperação) | 1,5 s |
| Intervalo total entre esquivas | ≈ 1,85 s |

- Prioridade de estado: esquiva > agachamento > corrida > caminhada > idle.
- Movimento relativo ao plano horizontal da câmera; diagonais normalizadas por `Input.get_vector`.
- Sem salto; gravidade apenas mantém corpo no chão.
- Esquiva sem invulnerabilidade (LOC-003 preservado) e sem estado `RECOVERY` separado.
- Tentativas durante ativo/recuperação/cooldown ignoradas, não reiniciam timer, não entram em fila; segurar Espaço não dispara novas esquivas.
- **LOC-001** (esquiva somente no chão) está **IMPLEMENTADO** e validado automatizada e manualmente; tentativas no ar são rejeitadas sem efeitos colaterais.
- Caso H (Alternativa A, LOC-001): esquiva iniciada legitimamente no chão continua até o fim normal da fase ativa ao cruzar uma borda; a gravidade permanece ativa, recuperação/cooldown são preservados e novas esquivas ficam bloqueadas no ar.
- **LOC-002** (redução física de altura no agachamento) está **IMPLEMENTADO**, validado por testes automatizados e com validação manual aprovada pelo usuário (ver seção 1.2).
- Arena de testes: `Scenes/debug/locomotion_test_arena.tscn`, executável com F6; diagnóstico pelo painel F3. Inclui `CrouchGate` (infraestrutura de teste) para validar passagem agachada.
- A geometria de rampas da arena (`Scripts/debug/ramp_geometry.gd`) e o `CrouchGate` são **infraestrutura de teste**, não padrão artístico ou arquitetural definitivo para os mapas do HERD.
- Regressão automatizada atual: **333/333** verificações nos quatro validadores + **14 testes GUT / 200 asserções** (LOC-002: 9 testes / 85 asserções).

---

## 1.2. Agachamento Físico (LOC-002) — Parâmetros e Comportamento

Valores/configuração (`@export` em `Scripts/player.gd`, sujeito a balanceamento; TAREFA 007.5):

| Parâmetro | Valor |
|---|---:|
| Altura do colisor em pé (`standing_collider_height`) | 1,2 |
| Altura do colisor agachado (`crouch_collider_height`, Decisão A) | 0,9 |
| Largura/profundidade do colisor | 0,6 × 0,6 |
| Transição de postura (Decisão B) | Instantânea, no mesmo frame de física (antes de `move_and_slide`) |
| Recurso de forma | `BoxShape3D` separado por instância (não muta recurso compartilhado) |

**Diferença entre estado lógico e postura física (Decisão H = separate):**
- `movement_state` (`MovementState`) permanece o estado lógico/animação (IDLE/WALK/RUN/CROUCH/DODGE).
- Postura física é independente e exposta por indicadores somente leitura: `is_physically_crouched()`, `is_forced_crouched()`, `get_collider_height()`.
- Em movimento forçado agachado (sem Ctrl, mas sem espaço para levantar), o estado lógico resolve como `CROUCH` para manter velocidade/animação coerentes (2,0 u/s). Em repouso forçado, o estado lógico pode ser `IDLE` com a flag física ativa (F3 mostra ambos).

**Regras de permanência forçada e levantamento (Decisões C/D):**
- C (stay): ao soltar Ctrl sob obstáculo baixo, o personagem permanece fisicamente agachado enquanto não houver espaço para levantar (sem overlap/teleporte).
- D (auto): ao recuperar espaço suficiente, levanta automaticamente se Ctrl não estiver pressionado; se Ctrl estiver pressionado, permanece agachado.
- Verificação de espaço: consulta `PhysicsDirectSpaceState3D.intersect_shape` com sonda de headroom reutilizada (máscara do corpo, exclui o próprio RID). Consulta usada ao tentar levantar / quando forçado com Ctrl solto (não a cada frame sem necessidade).

**Pés ancorados:** a troca de forma/posição do `CollisionShape3D` mantém o fundo do colisor no mesmo `y` local/global (pés preservados). Nó `CollisionShape3D` preservado (escala unitária).

**Esquiva / queda / aterrissagem (Decisões E/F/G, preservando LOC-001/003/004):**
- E (allow): pode iniciar esquiva estando agachado, desde que LOC-001 seja satisfeita (no chão, sem cooldown/recuperação/ativo). Sem invulnerabilidade (LOC-003).
- F (keep): durante a esquiva (fase ativa e recuperação) a postura física atual é mantida; não agacha/levanta automaticamente. Troca de postura só é avaliada no chão e fora de esquiva ativa/recuperação.
- G (keep): durante queda mantém a postura física atual; sem levantar no ar e sem alterar gravidade. Ao aterrissar, reavalia levantamento somente no chão, com espaço livre e sem Ctrl pressionado (aplica C/D).
- LOC-001/Caso H preservados: esquiva só inicia no chão; esquiva iniciada no chão continua ao cruzar borda; sem nova esquiva no ar; cooldown/recovery preservados.

**Arena / CrouchGate (infraestrutura de teste):**
- `CrouchGate` em `Scenes/debug/locomotion_test_arena.tscn` (posição local `(-8, 0, 5)`, área plana, afastado das rampas): dois pilares + barra baixa (`LowBar`) com vão livre de **1,0 m** (base em 0, topo do vão em 1,0). Bloqueia passagem em pé (1,2) e permite passagem agachado (0,9). Não é padrão de mapa.

---

## 2. Sistemas Previstos do Game Design (Não Implementados)

Os itens abaixo decorrem dos pilares confirmados em `docs/01_GAME_DESIGN.md`. Nenhum foi implementado; aguardam planejamento próprio e autorização via OpenSpec.

### 2.1. Exploração e Mundo

| Sistema | Pilar | Status | Observação |
|---|---|---|---|
| Navegação e descoberta de áreas | Exploração | `PENDENTE_IMPL` | Capítulos lineares sem retorno; transição por missões/arcanjos |
| Transição entre capítulos | Exploração | `PENDENTE_IMPL` | Aviso de missões perdíveis `PENDENTE` |
| Aldeias (NPCs, diálogos, comércio, missões, segredos) | Exploração | `PENDENTE_IMPL` | Ver `docs/09_SPRITE_CHECKLIST.md` NPCs |
| Missões secundárias (narrativas, não alteram julgamento) | Exploração | `PENDENTE_IMPL` | Podem ficar para trás |
| Progressão por mecânicas (sem XP/níveis) | Exploração | `PENDENTE_IMPL` | Design `PENDENTE` (GDD §3) |
| Inventário (mochila), moedas, itens de puzzle, colecionáveis | Exploração | `PENDENTE_IMPL` | Mochila confirmada (D-041); vida/dano/cura confirmados |
| Caderno: capítulo atual "desenhado", salvamento e animação de save | Exploração | `PENDENTE_IMPL` | D-040 |
| Codex do caderno (anjos, NPCs etc.) e descobertas | Exploração | `PENDENTE_IMPL` | Só por exploração e conversa; notificação no canto superior direito (D-040) |

### 2.2. Furtividade

| Sistema | Pilar | Status | Observação |
|---|---|---|---|
| Detecção por cones de visão | Furtividade | `PENDENTE_IMPL` | Ângulo, distância, obstáculos bloqueiam |
| Audição de passos/objetos | Furtividade | `PENDENTE_IMPL` | Raio de som, materiais afetam volume |
| Suspeita gradual + indicadores | Furtividade | `PENDENTE_IMPL` | UI: ícones suspeita/alerta/detecção |
| Comunicação de alertas entre inimigos | Furtividade | `PENDENTE_IMPL` | Propagação de estado |
| Patrulha, perseguição, fuga, re-esconder | Furtividade | `PENDENTE_IMPL` | Máquina de estados inimigo; pontos de patrulha definidos pelo level design (D-038) |
| Navegação dinâmica (rotas alternativas) | Furtividade | `PENDENTE_IMPL` | `PENDENTE` no GDD: dinâmico vs. manual |
| Objetos interativos destacados (aura/contorno) | Furtividade | `PENDENTE_IMPL` | Caixas móveis visualmente distintas |
| Reação à captura por rota | Furtividade | `PENDENTE_IMPL` | Rota pacifista: empurra o inimigo e foge; rota genocida: mata (D-039) |
| Affordance de subir/puxar caixas sem conflito | Furtividade | `PENDENTE_IMPL` | Visível/legível; não conflita com fuga ou desafios (D-042) |

### 2.3. Combate Ambiental

| Sistema | Pilar | Status | Observação |
|---|---|---|---|
| Arremessar pedras/objetos (distração) | Combate ambiental | `PENDENTE_IMPL` | Física + detecção inimigo |
| Derrubar árvores/estruturas | Combate ambiental | `PENDENTE_IMPL` | Destrutibilidade seletiva |
| Armadilhas ambientais | Combate ambiental | `PENDENTE_IMPL` | Espinhos, queda, fogo, empurrão |
| Manipular água/fogo/condições | Combate ambiental | `PENDENTE_IMPL` | Shaders + física |
| Empurrar inimigos para perigos | Combate ambiental | `PENDENTE_IMPL` | Interação física |
| Arcanjos multi-fase + armadilhas | Combate ambiental | `PENDENTE_IMPL` | Escolha matar/poupar no final |
| Anjos comuns básicos distribuídos no cenário com pontos de patrulha definidos | Combate ambiental | `PENDENTE_IMPL` | Posicionamento escolhido pelo level design; cruéis, alguns aliados secretos (D-038) |
| Atordoar anjos | Combate ambiental | `PENDENTE_IMPL` | Conforme rota/desenrolar do personagem (D-038) |
| Matar anjos (rota genocida) | Combate ambiental | `PENDENTE_IMPL` | Faca/corpo a corpo (D-038/D-039) |
| Defesa pacifista (aparar, contra-ataque curto, empurrão) | Combate ambiental | `PENDENTE_IMPL` | Mistura B+C por rota (D-039) |
| Captura: empurrar e fugir (pacifista) / matar (genocida) | Combate ambiental | `PENDENTE_IMPL` | D-039 |

### 2.4. Transformação Regional da Realidade

| Sistema | Pilar | Status | Observação |
|---|---|---|---|
| Esferas de transformação (descoberta, ativação) | Transformação | `PENDENTE_IMPL` | Uma região por esfera |
| Alternância ilimitada, reversível, sem custo | Transformação | `PENDENTE_IMPL` | Preserva posição do protagonista |
| Mudança: terreno, vegetação, obstáculos, caminhos | Transformação | `PENDENTE_IMPL` | Materials, meshes, navigation |
| Mudança: condições (água, vento, fogo), iluminação, som | Transformação | `PENDENTE_IMPL` | WorldEnvironment, audio |
| Inimigos adaptam rotas; alguns resistem | Transformação | `PENDENTE_IMPL` | Não decididos desaparecimento/substituição |
| Usos: puzzles, armadilhas, fugas, segredos, chefes, restauração | Transformação | `PENDENTE_IMPL` | Exemplos: floresta↔oceano, deserto↔floresta |
| **PENDENTE CRÍTICO**: terreno some sob protagonista, preservar colisões/objetos/inimigos, acesso à esfera retorno, diferenciar reversível vs. restauração permanente | Transformação | `PENDENTE_IMPL` | GDD §7 |

### 2.5. Restauração Ambiental

| Sistema | Pilar | Status |
|---|---|---|
| Plantar árvores, ajudar animais/ecossistemas | Meio ambiente | `PENDENTE_IMPL` |
| Resolver problemas ambientais nas aldeias | Meio ambiente | `PENDENTE_IMPL` |
| Consequências visuais no cenário (persistentes) | Meio ambiente | `PENDENTE_IMPL` |
| Vínculo com moralidade principal | Meio ambiente | `PENDENTE` |

### 2.6. Derrota, Checkpoint, Salvamento

| Sistema | Pilar | Status | Observação |
|---|---|---|---|
| Checkpoints específicos e fixos (entrada regiões, pós-chefes) | Progressão | `PENDENTE_IMPL` | Pontos específicos e fixos (D-043); usados no respawn pós-morte |
| Regra exata de ativação | Progressão | `PENDENTE` | |
| Salvamento manual ≠ checkpoint (reaparece onde salvou; não cria checkpoint) | Progressão | `PENDENTE_IMPL` | D-040/D-043: salva apenas a posição exata para reentrada; respawn pós-morte usa só checkpoints fixos |
| Caderno como save (capítulo desenhado, animação de save) | Progressão | `PENDENTE_IMPL` | D-040 |
| Codex e descobertas; notificação no canto superior direito | Progressão | `PENDENTE_IMPL` | D-040; liberado por exploração e conversa |
| Dano até a morte; causas: anjos, NPCs maldosos, animais etc. | Progressão | `PENDENTE_IMPL` | D-041 |
| Retorno ao checkpoint ativado mais recente (fixo) | Progressão | `PENDENTE_IMPL` | D-041/D-043 |
| Cura com bandagens etc. e mochila de itens | Progressão | `PENDENTE_IMPL` | D-041 |
| Persistência: cenário, inimigos, transformações, objetos, missões | Progressão | `PENDENTE_IMPL` | |
| Segurança de locais de salvamento | Progressão | `PENDENTE` | |

### 2.7. Moralidade e Desfechos

| Sistema | Pilar | Status |
|---|---|---|
| Escolhas matar/poupar arcanjos → consequências | Moralidade | `PENDENTE_IMPL` |
| Rota bondosa (Éden acolhedor) vs. cruel (eu corrompido) | Moralidade | `PENDENTE_IMPL` |
| Limiar de moralidade, rotas mistas | Moralidade | `PENDENTE` |
| Leão em rota cruel, final duplo corrompido | Moralidade | `PENDENTE` |
| Encontro com Deus (sobrevivência, não matar/poupar) | Moralidade | `PENDENTE_IMPL` |

### 2.8. Chefes e Arcanjos

| Sistema | Pilar | Status |
|---|---|---|
| Arcanjos principais (mín. 5: Miguel, Gabriel, Rafael + 2) | Chefes | `PENDENTE_IMPL` |
| Múltiplas fases com armadilhas ambientais | Chefes | `PENDENTE_IMPL` |
| Debilitados no chão → escolha matar/poupar | Chefes | `PENDENTE_IMPL` |
| Arcanjos secundários / minibosses | Chefes | `PENDENTE_IMPL` |
| Deus (encontro final, sobrevivência, vai embora) | Chefes | `PENDENTE_IMPL` |

### 2.9. Interação e Objetos

| Sistema | Pilar | Status |
|---|---|---|
| Empurrar / puxar / arrastar objetos | Interação | `PENDENTE_IMPL` |
| Carregar / arremessar objetos | Interação | `PENDENTE_IMPL` |
| Interagir / usar esfera / alavanca / botão | Interação | `PENDENTE_IMPL` |
| Coletar itens, abrir baús | Interação | `PENDENTE_IMPL` |
| Escalar / descer escadas | Interação | `PENDENTE_IMPL` |
| Subir em caixas (`climb_box`) | Interação | `PENDENTE_IMPL` |
| Empurrar inimigo / escapar de agarrão | Interação | `PENDENTE_IMPL` |

- Subir em caixas (`climb_box`): aprovado (D-042); a forma de subir ou puxar a caixa deve ser visível/legível e não pode conflitar com fuga ou desafios.
- Empurrar inimigo / escapar de agarrão: defesa por rota (D-039).

### 2.10. Saúde, Dano, Morte, Cura e Mochila

Confirmado pelo criador em 26/12/2026 (D-041); ainda não implementado.

| Sistema | Pilar | Status | Observação |
|---|---|---|---|
| Vida e dano até a morte | Progressão | `PENDENTE_IMPL` | D-041 |
| Causas de morte: ataques de anjos, NPCs maldosos, animais etc. | Progressão | `PENDENTE_IMPL` | D-041 |
| Retorno ao checkpoint ativado mais recente (ponto fixo) | Progressão | `PENDENTE_IMPL` | D-041/D-043; o save manual não cria checkpoint |
| Cura com bandagens etc. | Progressão | `PENDENTE_IMPL` | D-041 |
| Mochila para guardar itens | Exploração | `PENDENTE_IMPL` | D-041 |

### 2.11. Caderno, Descobertas e Notificações

Confirmado pelo criador em 26/12/2026 (D-040); ainda não implementado.

| Sistema | Pilar | Status | Observação |
|---|---|---|---|
| Caderno com capítulo atual "desenhado" | Exploração | `PENDENTE_IMPL` | D-040 |
| Animação de save no caderno | Exploração | `PENDENTE_IMPL` | D-040 |
| Save manual salva a posição exata para reentrada, sem criar checkpoint | Exploração | `PENDENTE_IMPL` | D-040/D-043; não interfere no respawn pós-morte, que usa checkpoints fixos |
| Codex de anjos, NPCs etc. liberado por exploração e conversa | Exploração | `PENDENTE_IMPL` | D-040 |
| Notificação no canto superior direito ao descobrir algo novo | Exploração | `PENDENTE_IMPL` | D-040 |

### 2.12. Infraestrutura

| Sistema | Pilar | Status |
|---|---|---|
| Handoff dinâmico de câmera (`OverviewCamera`) | Infra | `PENDENTE_IMPL` |
| Ação `interact` (reservada; usos previstos pelos sistemas aprovados) | Infra | `PROPOSTO` |
| Inventário, salvamento, caderno/codex, IA de inimigos | Diversos | `PENDENTE_IMPL` |

---

## 3. Pendências Específicas de Locomoção (aprovadas)

| Item | Status | Observação |
|---|---|---|
| LOC-001 — esquiva somente no chão | `IMPLEMENTADO` | Validado automatizada e manualmente; Caso H Alternativa A; change OpenSpec arquivada |
| LOC-002 — agachamento reduz altura física (colisor) | `IMPLEMENTADO` | Velocidade já implementada (TAREFA 003). Altura física 0,9 m (Decisão A), transição instantânea (B), stay/auto sob obstáculo (C/D), esquiva agachada permitida/mantém postura (E/F), queda mantém postura (G), estado lógico separado da postura física (H). Validado por testes automatizados e validação manual aprovada pelo usuário. |
| LOC-003 — esquiva sem invulnerabilidade | `CONFIRMADO` | Nenhuma invulnerabilidade introduzida; preservado para combate |
| LOC-004 — cooldown anti-spam (1,5 s) | `IMPLEMENTADO` | Validado (TAREFA 003.2) |
| Refinar estado `DODGE` durante recuperação (avaliar `RECOVERY`) | `PENDENTE` | TAREFA 009 |
| Avaliar distância efetiva da esquiva (desaceleração prolonga deslocamento) | `PENDENTE` | TAREFA 010 |

---

## 4. Regras de Evolução

- Implementar apenas sistemas aprovados pelo criador (ver `04_ROADMAP.md` e `05_DECISIONS.md`).
- Seguir fluxo `AGENTS.md`: análise → implementação → validação.
- Alterações complexas passam por OpenSpec: `openspec-propose` → revisão → `openspec-apply-change` → validação → `openspec-archive-change`.
- Não confundir aprovação de Game Design com implementação.
- Preservar decisões LOC-001 a LOC-004 com seus estados atuais.

---

## 5. Referências

- `docs/01_GAME_DESIGN.md` — requisitos narrativos e mecânicos
- `docs/02_TECHNICAL_ARCHITECTURE.md` — arquitetura que suporta os sistemas
- `docs/04_ROADMAP.md` — tarefas de implementação
- `docs/05_DECISIONS.md` — decisões técnicas (D-XXX, LOC-XXX)
- `docs/06_PROGRESS.md` — histórico de validações
- `docs/08_ART_DIRECTION.md` — requisitos visuais dos sistemas
- `docs/09_SPRITE_CHECKLIST.md` — assets necessários por sistema
- `docs/10_TILESET_CHECKLIST.md` — ambientes necessários por sistema
- `openspec/specs/` — especificações formais vigentes (OpenSpec)
- `tests/validate_ramp_geometry.gd` — validador físico das rampas da arena
- `tests/gut/test_locomotion_arena.gd` — testes comportamentais de integração da arena
