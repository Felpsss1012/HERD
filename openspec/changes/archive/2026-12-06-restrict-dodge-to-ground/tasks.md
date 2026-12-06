# Tasks

## 1. Preparação e decisão pendente

- [x] 1.1 Confirmar com o usuário a decisão do Caso H (esquiva iniciada no chão cruza borda de plataforma): adotar recomendação de **continuar** a esquiva até o término normal da fase ativa, ou escolher alternativa. Verificação: decisão registrada na conversa/aprovação antes do apply; sem decisão, a implementação do Caso H não deve ser codificada além do gate de início. **Aprovado pelo usuário: Alternativa A (continuar).**
- [x] 1.2 Revisar `Scripts/player.gd` e `tests/validate_locomotion.gd` nos pontos mapeados (can_dodge, _physics_process, timers, teleporte de testes) e confirmar que não há outro ponto de início de esquiva. Verificação: inspeção concluída; único início é `_start_dodge()` em `player.gd:138` guardado por `can_dodge()`; `debug_overlay.gd` e testes apenas consultam `can_dodge()`.

## 2. Implementação do gate LOC-001 (apply futuro)

- [x] 2.1 Alterar `can_dodge()` em `Scripts/player.gd` para exigir contato válido com o chão (`is_on_floor()`) além dos timers/cooldown existentes. Verificação: teste headless novo mostra esquiva bloqueada no ar e permitida no chão.
- [x] 2.2 Garantir que tentativas rejeitadas no ar não alterem estado/timers/velocidade vertical nem enfileirem esquiva (sem buffer). Verificação: testes headless cobrem queda + Espaço pressionado/repetido e confirmam ausência de efeitos colaterais.
- [x] 2.3 Confirmar que `Scripts/debug/debug_overlay.gd` reflete indisponibilidade no ar sem duplicar lógica (uso de `can_dodge()`). Verificação: leitura do código + validação manual com F3 em queda. **Código confirmado (usa `can_dodge()`); validação manual F3 aprovada pelo usuário na terceira validação (TAREFA 007.2, 2026-12-06).**

## 3. Testes automatizados (apply futuro)

- [x] 3.1 Adicionar teste: esquiva disponível no chão parado (regressão) e em movimento (walk/run). Verificação: `validate_locomotion.gd` passa no cenário.
- [x] 3.2 Adicionar teste: esquiva bloqueada durante queda real (corpo sem contato de chão), estado `DODGE` não ativa, velocidade vertical não alterada pela tentativa rejeitada. Verificação: asserções passam em cenário físico headless.
- [x] 3.3 Adicionar teste: cooldown não reinicia por tentativa rejeitada no ar. Verificação: cooldown restante permanece coerente/zero conforme caso.
- [x] 3.4 Adicionar teste: Espaço mantido durante queda não dispara esquiva automática ao aterrissar; pressão repetida no ar não enfileira. Verificação: após aterrissagem, nenhuma esquiva inicia sem novo pressionamento válido.
- [x] 3.5 Adicionar teste: aterrissagem com cooldown encerrado permite esquiva; aterrissagem com cooldown ativo bloqueia. Verificação: ambos cenários passam.
- [x] 3.6 Adicionar teste: rampa/superfície inclinada válida permite esquiva (contato de chão). Verificação: cenário em rampa passa.
- [x] 3.7 Adicionar teste: tentativa no ar próximo a parede não inicia esquiva. Verificação: cenário passa.
- [x] 3.8 Adicionar teste do Caso H conforme decisão aprovada (Alternativa A: continuar esquiva ativa ao cruzar borda; sem nova esquiva no ar). Verificação: cenário de borda passa com comportamento aprovado.
- [x] 3.9 Rodar regressão completa dos validadores. Verificação: `validate_foundation.gd` (28), `validate_character_prototype.gd` (42), `validate_locomotion.gd` (210) e `validate_ramp_geometry.gd` (53) passam com exit 0; total 333/333 verificações e 5/5 testes GUT (115 asserções).

## 4. Validação manual e documentação (apply futuro)

- [x] 4.1 Validar manualmente no Godot: queda + Espaço (sem esquiva), aterrissagem + Espaço (esquiva ok), Espaço segurado na queda (sem auto-esquiva), cooldown após aterrissagem, rampa, borda de plataforma (Caso H). Verificação: checklist manual registrado. **Aprovado pelo usuário: todos os cenários da terceira validação manual (2026-12-06).**
- [x] 4.2 Atualizar docs de sistema/decisão apenas se necessário para refletir LOC-001 implementado (sem promover decisões pendentes). Verificação: `git diff --check` limpo e docs coerentes. **`docs/03_SYSTEMS.md`, `docs/04_ROADMAP.md`, `docs/05_DECISIONS.md` (D-033) e `docs/07_AI_HANDOFF.md` atualizados.**

## Workflow follow-up

- Apresentar proposta para revisão/aprovação externa antes de `openspec-apply-change`.
- Após aprovação, aplicar em change separada (`openspec-apply-change`) com implementação mínima e testes.
- Arquivar a change somente após validação e autorização explícita.
