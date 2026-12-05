# 04 — Roadmap

> **Legenda de status:** `CONFIRMADO` · `PROPOSTO` · `PENDENTE`.
> Itens marcados `PROPOSTO` são sugestões técnicas aguardando validação do criador — não são compromissos de escopo.

## Concluído

| # | Tarefa | Status |
|---|---|---|
| 001 | Fundação do projeto (auditoria, estrutura, documentação, cena mínima, input) | `CONFIRMADO` — concluída |
| 002 | Protótipo 2.5D: personagem 2D em mundo 3D, câmera inclinada, movimento em 8 direções | `CONFIRMADO` — concluída |
| 002.1 | Consolidação do protótipo e validação automatizada | `CONFIRMADO` — concluída |
| 003 | Locomoção: corrida, agachamento, esquiva e máquina de estados | `CONFIRMADO` — concluída |
| 003.1 | Oito orientações visuais com espelhamento e histerese de 5° | `CONFIRMADO` — concluída; aprovada manualmente |
| 003.2 | Correção do input de Shift/Ctrl, painel F3 e cooldown de esquiva | `CONFIRMADO` — concluída; aprovada manualmente |
| 004 | Consolidação da documentação e preparação do Git | `CONFIRMADO` — concluída; commitada/publicada (`1d13af8`) |
| 005 | Inicializar OpenSpec e migrar o planejamento | `CONFIRMADO` — concluída; OpenSpec 2.3.0, schema `spec-driven`, skills OpenCode, commit `07ce461` |
| 006 | Diagnóstico do RTK e do roteamento gratuito (OpenCode) | `CONFIRMADO` — concluída (investigativa; sem alterações de código/config global) |
| 006.1 | Configuração segura das ferramentas (RTK/router/modelos) no projeto | `CONFIRMADO` — concluída; router do projeto em `mode: off` (ver D-029) |

## Próximas tarefas candidatas (`PROPOSTO` — ordem sugerida, aguarda aprovação)

| # | Tarefa | Justificativa |
|---|---|---|
| 006.2 | Consolidar integralmente o Game Design v1.1 | Contexto narrativo completo será disponibilizado em tarefa específica; preservar antes de decisões de design não confirmadas |
| 007 | LOC-001 — permitir esquiva somente no chão | Requisito aprovado, ainda não implementado (via OpenSpec) |
| 008 | LOC-002 — reduzir a altura física do colisor ao agachar | Redução de velocidade já implementada; falta a altura (via OpenSpec) |
| 008.1 | Padronização artística e integração dos sprites | Necessária antes da expansão de conteúdo visual; arte final humana (sem IA para arte final) |
| 009 | Refinar o estado `DODGE` durante a recuperação | Avaliar estado `RECOVERY` separado ou manutenção do comportamento atual |
| 010 | Avaliar a distância efetiva da esquiva | A distância nominal é 3,0; o deslocamento total inclui desaceleração |
| 011 | Validar desempenho gráfico e meta de 30 FPS | Plataforma-alvo inclui hardware modesto (GPU integrada) |
| 012 | Configurar exportação Windows/Linux | Ainda não configurada |
| 013 | Validar o projeto em Linux | Nenhuma execução Linux realizada até agora |

## Fora de escopo até nova ordem

- Sistemas de gameplay avançados (furtividade, combate, transformação da realidade, inventário, salvamento, IA).
- Dependências externas, plugins ou GDExtensions.
- Desenvolvimento de roteador próprio como requisito obrigatório para continuar o HERD (pode ser avaliado separadamente, sem bloquear gameplay/docs).
- Commits ou pushes automáticos sem autorização explícita.
- Reorganização de pastas existentes apenas por convenção.
