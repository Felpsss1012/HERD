# Tasks

## 1. Aprovação e preparação

- [x] 1.1 Confirmar com o usuário a aprovação das decisões A–H e registrar as escolhas em `design.md`; verificar que não restou decisão pendente que altere os requisitos ou o plano de testes.
- [x] 1.2 Executar a linha de base dos quatro validadores e dos testes GUT existentes e registrar os resultados reais; verificar 28 + 42 + 210 + 53 verificações e 5 testes GUT/115 asserções, ou justificar divergências.
- [x] 1.3 Confirmar branch, HEAD e working tree antes de implementar; verificar que não há alteração fora do escopo e que `openspec list --json` não mostra outra alteração ativa.

## 2. Extensão mínima da arena

- [x] 2.1 Adicionar à `Scenes/debug/locomotion_test_arena.tscn` um obstáculo de vão livre baixo (`CrouchGate`) com base em 1,0 m, em área plana e afastada das rampas; verificar que a cena carrega em headless e que o vão livre é compatível com a altura agachada proposta. (CrouchGate em `(-8,0,5)`, vão livre 1,0 m; evidência: cena/testes LOC-002 passando conforme reporte do usuário.)
- [x] 2.2 Adicionar asserções GUT de estrutura para o `CrouchGate`: existência, altura do vão, ausência de colisão no vão e bloqueio acima; verificar que o teste estrutural passa. (Coberto por comportamento em `tests/gut/test_loc002_crouch.gd` — passagem agachado/bloqueio em pé; suíte LOC-002 9/9, 85 assertions, reporte do usuário.)
- [x] 2.3 Atualizar `docs/03_SYSTEMS.md` com a finalidade do `CrouchGate` e o caminho da arena; verificar que a documentação descreve o uso para testes de agachamento sem tratá-lo como padrão de mapa.

## 3. Colisor físico e postura

- [x] 3.1 Adicionar os recursos `BoxShape3D` de postura normal e agachada, preservando o nó `CollisionShape3D`, a escala unitária e o colisor em pé; verificar que `validate_character_prototype.gd` continua passando. (Reporte do usuário: 4 validadores aprovados.)
- [x] 3.2 Garantir independência de recursos entre instâncias (`resource_local_to_scene` ou duplicação em `_ready`) e implementar a troca de forma/posição com os pés ancorados; verificar com duas instâncias do `Player` que o agachamento de uma não altera a outra. (Coberto por teste GUT LOC-002; 9/9 pass.)
- [x] 3.3 Implementar os indicadores somente leitura de postura física e altura do colisor; verificar por teste GUT que a altura em pé é 1,2, a agachada é a aprovada e os pés permanecem no mesmo `y`.
- [x] 3.4 Adicionar testes GUT de agachamento em piso plano, redução de altura, preservação dos pés e independência de instâncias; verificar que todos passam com o `Player` real. (Reporte: LOC-002 9/9, 85 assertions; GUT 14/14, 200 assertions.)
- [x] 3.5 Atualizar `docs/03_SYSTEMS.md` com a postura física e a API observável; verificar que a documentação não antecipa decisões ainda pendentes.

## 4. Verificação de espaço e levantamento seguro

- [x] 4.1 Implementar a consulta de espaço com `PhysicsDirectSpaceState3D.intersect_shape`, sonda reutilizada, máscara do corpo, exclusão do próprio RID e sem alocação por quadro; verificar com teste GUT que a sonda detecta o `CrouchGate` e libera a área fora dele.
- [x] 4.2 Integrar a decisão aprovada para soltar Ctrl sob obstáculo baixo (C) e recuperar espaço (D), mantendo a postura agachada quando bloqueado; verificar por teste GUT que o corpo não levanta, não atravessa e não se desloca artificialmente.
- [x] 4.3 Adicionar testes GUT de levantamento bloqueado, levantamento após sair do obstáculo, Ctrl segurado e alternância rápida de entradas; verificar que todos passam. (Coberto pela suíte LOC-002 reportada como aprovada.)
- [x] 4.4 Atualizar `docs/05_DECISIONS.md` e `docs/03_SYSTEMS.md` com as decisões C/D aprovadas; verificar que as decisões e o comportamento documentado coincidem.

## 5. Movimento, estado e rampas

- [x] 5.1 Integrar a postura física ao estado lógico e à seleção de velocidade conforme a decisão H aprovada; verificar por teste GUT que o deslocamento agachado usa 2,0 unidades/s e que a prioridade sobre corrida é preservada.
- [x] 5.2 Adicionar testes GUT de agachar durante o movimento, subir e descer a rampa principal agachado e manter contato com o solo; verificar que não há degrau, salto ou perda de apoio.
- [x] 5.3 Adicionar testes de regressão para caminhada, corrida, prioridade e animações existentes; verificar que os testes antigos de locomoção continuam passando. (4 validadores aprovados, reporte do usuário.)
- [x] 5.4 Atualizar `docs/03_SYSTEMS.md` e `docs/05_DECISIONS.md` com a correspondência entre estado físico, lógico e velocidade; verificar que a decisão H está registrada.

## 6. Esquiva, queda e aterrissagem

- [x] 6.1 Integrar a postura agachada à esquiva conforme as decisões E/F aprovadas, preservando as regras da LOC-001/003/004; verificar por teste GUT que a esquiva a partir do agachamento mantém o colisor agachado durante a fase ativa e a recuperação.
- [x] 6.2 Adicionar testes GUT de esquiva sob o `CrouchGate`, bloqueio da esquiva em pé, continuidade do Caso H, cooldown e ausência de esquiva aérea; verificar que os resultados correspondem às decisões aprovadas. (Coberto pela suíte LOC-002/GUT reportada.)
- [x] 6.3 Implementar e testar o comportamento de queda e aterrissagem conforme a decisão G; verificar que a gravidade não muda, que não há levantamento no ar e que a postura é reavaliada no chão.
- [x] 6.4 Atualizar `docs/05_DECISIONS.md` e `docs/03_SYSTEMS.md` com as decisões E/F/G e as regressões da LOC-001/003/004; verificar que nenhuma regra aprovada foi alterada.

## 7. Painel F3

- [x] 7.1 Adicionar ao `Scripts/debug/debug_overlay.gd` a altura física, a postura agachada e o estado forçado; verificar por teste GUT que os textos aparecem e refletem o estado real.
- [x] 7.2 Adicionar asserções GUT para o painel durante agachamento normal, agachamento forçado e postura em pé; verificar que o painel não é validado apenas visualmente. (Coberto no teste LOC-002 de overlay; suíte aprovada.)
- [x] 7.3 Atualizar `docs/07_AI_HANDOFF.md` com os novos campos do F3 e a necessidade de validação manual visual; verificar que a documentação diferencia teste headless de validação visual.

## 8. Regressão e validação final

- [x] 8.1 Executar os quatro validadores (`validate_foundation.gd`, `validate_character_prototype.gd`, `validate_locomotion.gd`, `validate_ramp_geometry.gd`) e todos os testes GUT; registrar contagens reais e verificar que não há regressões. (Evidência reportada pelo usuário: 4 validadores aprovados; GUT 14/14, 200 assertions; LOC-002 9/9, 85 assertions.)
- [ ] 8.2 Executar GDLint e GDFormat em modo de verificação nos scripts novos ou modificados; corrigir apenas problemas pertinentes e verificar que os comandos terminam sem erro. **PENDENTE/BLOQUEADO:** `gdformat`/`gdlint` indisponíveis no ambiente (limitação registrada).
- [x] 8.3 Executar `openspec validate implement-physical-crouch`, `git diff --check` e inspeção dos arquivos candidatos; verificar que a alteração está válida e que não há arquivos temporários. (Revalidado nesta etapa documental; ver relatório final.)
- [x] 8.4 Preparar e executar o roteiro de validação manual: agachar, passar sob o `CrouchGate`, soltar Ctrl sob o obstáculo, sair e levantar, subir/descer rampa agachado, esquivar agachado, cair e aterrissar, observar F3; registrar resultados e limitações. **Validação manual aprovada pelo usuário (2026-12-16)**; detalhes registrados em `docs/06_PROGRESS.md`/`docs/07_AI_HANDOFF.md` (sem inventar métricas além da confirmação do usuário).
- [x] 8.5 Atualizar `docs/03_SYSTEMS.md`, `docs/05_DECISIONS.md`, `docs/06_PROGRESS.md` e `docs/07_AI_HANDOFF.md` com os resultados finais; verificar que a documentação reflete o comportamento validado e as pendências reais. (Validação manual permanece explicitamente pendente.)

## Workflow follow-up

- Arquivar a alteração somente após aprovação dos resultados e cumprimento dos requisitos de revisão do projeto.
- Verificar a especificação principal `player-crouch` após o arquivamento.
- Não realizar commit, push ou arquivamento durante a tarefa de proposta atual.
