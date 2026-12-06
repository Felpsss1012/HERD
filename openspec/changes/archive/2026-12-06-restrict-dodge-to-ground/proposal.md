# Proposal

## Why

A decisão LOC-001 (confirmada em `docs/05_DECISIONS.md`) exige que a esquiva só possa ser iniciada no chão, mas o controlador atual (`Scripts/player.gd`) permite iniciar a esquiva no ar porque `can_dodge()` verifica apenas timers/cooldown. A proposta define o menor ajuste planejado para alinhar o comportamento ao requisito aprovado, sem alterar balanceamento nem mecânicas fora de escopo.

## What Changes

- Restringir o início da esquiva para ocorrer apenas quando houver contato válido com o chão (`is_on_floor()` / estado de chão já usado pelo controlador).
- Manter o cooldown, a recuperação, a duração ativa, a distância nominal e a ausência de invulnerabilidade exatamente como estão.
- Garantir que tentativas rejeitadas no ar não iniciem estado `DODGE`, não alterem timers de cooldown/recuperação, não alterem velocidade vertical e não sejam armazenadas para execução automática ao aterrissar.
- Fazer o painel F3 refletir a indisponibilidade da esquiva durante queda/ausência de chão (por meio da mesma regra de disponibilidade).
- Planejar testes automatizados headless e validação manual focada em queda, aterrissagem, spam de Espaço no ar e rampas.
- **Sem mudança de balanceamento** (valores numéricos preservados).
- **Sem novas mecânicas** (sem pulo, sem stamina, sem invulnerabilidade, sem buffer de input).

## Capabilities

### New Capabilities
- `player-dodge`: Regras de disponibilidade e início da esquiva do protagonista (condição de chão, cooldown/recuperação preservados, rejeição segura de tentativas inválidas e observabilidade via diagnóstico).

### Modified Capabilities
- (nenhuma — não existem specs OpenSpec prévias para este comportamento)

## Impact

- Código alvo (implementação futura, não nesta proposta): `Scripts/player.gd` (provável ajuste localizado em `can_dodge()` e/ou guarda de início).
- Diagnóstico: `Scripts/debug/debug_overlay.gd` já consome `can_dodge()`; deve refletir o bloqueio sem lógica duplicada.
- Testes alvo: `tests/validate_locomotion.gd` (novos casos LOC-001) e regressão dos 237 checks existentes (fundação/protótipo/locomoção).
- Cena: `Scenes/Player.tscn` sem alteração esperada (valores exportados preservados).
- Sem impacto em render, assets, input map, cenas de mundo, ou sistemas não relacionados (combate, furtividade, inventário, transformação).