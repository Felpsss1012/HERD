# Design

## Context

Ver `proposal.md` (Why/What). LOC-001 (`docs/05_DECISIONS.md`) exige que a esquiva só inicie no chão. O comportamento atual permite iniciar no ar.

Estado atual observado (`Scripts/player.gd`):
- `can_dodge()` (l. 221-224) retorna `true` apenas com base em timers: `_dodge_timer`, `_dodge_recovery_timer`, `_dodge_cooldown_timer`. Não verifica contato com o chão.
- `_physics_process()` (l. 111-156): aplica gravidade se `not is_on_floor()`; atualiza timers/cooldown; lê input de esquiva e chama `can_dodge()`; se iniciou, processa esquiva e chama `move_and_slide()`; durante recuperação desacelera e chama `move_and_slide()`; caso normal processa movimento e chama `move_and_slide()`.
- `is_on_floor()` no início do frame reflete o resultado do último `move_and_slide()` (semântica padrão do `CharacterBody3D` no Godot 4). Isso torna o contato de chão disponível para a decisão de início.
- `_start_dodge()` (l. 276-296) define direção, timers (`_dodge_timer`, `_dodge_recovery_timer`), velocidade alvo e estado `DODGE`; não zera velocidade vertical.
- Durante a esquiva ativa, a gravidade já é aplicada antes do branch de esquiva (l. 113-114), então uma esquiva no ar já cai verticalmente hoje; o problema é o *início* indevido.
- `Scripts/debug/debug_overlay.gd` exibe disponibilidade usando `player.can_dodge()` e cooldown usando `get_dodge_cooldown_remaining()`.
- Testes (`tests/validate_locomotion.gd`) pressupõem que esquiva fica disponível quando timers acabam; `_teleport_player()` aguarda assentamento no chão.

Restrições: mudança pequena/localizada; preservar valores/parâmetros; sem pulo/stamina/invulnerabilidade/buffer; sem alterar cenas/assets/render; 237 checks existentes devem permanecer verdes.

## Goals / Non-Goals

**Goals:**
- Bloquear início de esquiva sem contato válido com o chão (LOC-001).
- Centralizar a regra de disponibilidade para evitar divergência entre gameplay e F3.
- Garantir que tentativas rejeitadas no ar não tenham efeitos colaterais.
- Cobrir casos de queda, aterrissagem, Espaço mantido, spam no ar e rampas em testes.

**Non-Goals:**
- Não implementar LOC-002 (altura física do colisor no agachamento).
- Não alterar distância/duração/recuperação/cooldown/velocidades.
- Não adicionar invulnerabilidade, stamina, buffer de input, coyote time, pulo ou esquiva aérea.
- Não refatorar a máquina de estados além do necessário para LOC-001.
- Não alterar balanceamento nem animação/arte.

## Decisions

### Decisão 1 — Gate de chão centralizado em `can_dodge()`
- **Escolha:** adicionar a condição de contato com o chão na verificação de disponibilidade (`can_dodge()`), mantendo as verificações de timers existentes.
- **Racional:** ponto único de verdade; `_physics_process()` já usa `can_dodge()`; o F3 (`debug_overlay.gd`) já usa `can_dodge()`, então a UI reflete o bloqueio sem duplicar regra. Alteração mínima e localizada.
- **Alternativas consideradas:**
  - Verificar chão apenas em `_physics_process()` antes de chamar `_start_dodge()`: funciona para gameplay, mas deixa `can_dodge()`/F3 divergentes (mostraria "disponível" no ar). Rejeitada.
  - Verificar chão em `_start_dodge()`: redundante e tardio; `_start_dodge()` não deve ser chamado quando inválido. Rejeitada como solução principal (pode ser defesa extra opcional, mas desnecessária).
  - Criar estado/método novo de "pode iniciar esquiva no chão" separado: sobreengenharia para o escopo. Rejeitada.

### Decisão 2 — Sem buffer de esquiva ao aterrissar
- **Escolha:** entrada rejeitada no ar é apenas ignorada; não há enfileiramento.
- **Racional:** requisito explícito do usuário; evita mecânica nova acidental; mantém previsibilidade.
- **Alternativa:** buffer curto (input buffering) ao aterrissar — rejeitada por ampliar escopo e exigir nova decisão de design.

### Decisão 3 — Caso H (borda de plataforma durante esquiva ativa): Alternativa A aprovada
- **Contexto:** LOC-001 define restrição de *início*. Hoje a gravidade já é aplicada durante a esquiva quando `not is_on_floor()`; se a esquiva começa no chão e cruza uma borda, o corpo já passa a cair.
- **Decisão aprovada pelo usuário:** **Alternativa A — continuar** a esquiva ativa até o término normal da fase ativa/recuperação já existentes.
- **Racional:** menor mudança; respeita literalmente LOC-001 (início); evita interrupção abrupta; comportamento físico vertical já é consistente (gravidade continua). A janela é curta (0,35 s ativa).
- **Alternativas consideradas:**
  - Interromper esquiva ao perder chão: mais restritivo, mas introduz estado de cancelamento (o que fazer com cooldown/recuperação/velocidade?) e muda sensação; requer decisão adicional. Rejeitada.
  - Interromper impulso horizontal mas manter recuperação/cooldown: complexo e ainda exige definição. Rejeitada.
- **Status:** APROVADO pelo usuário (Alternativa A). A implementação deve preservar continuidade da esquiva ativa, gravidade normal, recuperação e cooldown; não deve permitir nova esquiva no ar.

### Decisão 4 — Testes headless com física real
- **Escolha:** validar LOC-001 com cenários que realmente deixam o corpo no ar (ex.: desabilitar colisão do chão temporariamente / mover para posição sem suporte / usar queda real) e confirmar `is_on_floor()` falso antes da tentativa.
- **Racional:** o prompt exige evitar testes que apenas simulem artificialmente `is_on_floor()` sem validar comportamento físico.
- **Alternativa:** mock direto de estado — rejeitada.

### Decisão 5 — Observabilidade F3
- **Escolha:** nenhum novo campo no F3; a linha existente "Esquiva disponível" passa a incluir o critério de chão por usar `can_dodge()`.
- **Racional:** painel já mostra disponibilidade e cooldown; adicionar campo duplicado seria ruído.
- **Alternativa:** mostrar "motivo do bloqueio" (cooldown/ar/recuperação) — útil, mas fora do escopo mínimo; pode ser futuro.

## Risks / Trade-offs

- [Risco] `is_on_floor()` depende do `move_and_slide()` anterior; em casos de rampa/edge, pode haver frames limítrofes. → Mitigação: usar a mesma definição já usada pelo movimento; testar rampa válida e queda real; não inventar tolerância customizada.
- [Risco] Alterar `can_dodge()` afeta todos os chamadores (gameplay e F3). → Mitigação: efeito desejado; cobrir com testes de regressão existentes.
- [Risco] Testes existentes podem assumir que esquiva é possível sempre que timers estão zerados (ex.: após teleporte). → Mitigação: `_teleport_player()` já aguarda assentamento no chão; revisar testes de esquiva para garantir chão antes de pressionar.
- [Risco] Caso H sem decisão explícita pode gerar comportamento inesperado. → Mitigação: documentar recomendação e marcar como pendente; validar manualmente.

## Migration Plan

- Sem migração de dados/saves/assets.
- Rollback simples: reverter alteração localizada em `can_dodge()` (e testes associados da change) se necessário.
- Não há deploy externo; validação por testes headless + Godot manual.

## Open Questions

- Nenhuma. Caso H foi resolvido: Alternativa A aprovada pelo usuário (continuar esquiva ativa ao cruzar borda; sem nova esquiva no ar).