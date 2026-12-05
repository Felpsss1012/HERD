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
| 004 | Consolidação da documentação e preparação do Git | `CONFIRMADO` — concluída; commit aguarda autorização |

## Próximas tarefas candidatas (`PROPOSTO` — ordem sugerida, aguarda aprovação)

| # | Tarefa | Justificativa |
|---|---|---|
| 005 | Inicializar OpenSpec e migrar o planejamento | Decisão aprovada: OpenSpec obrigatório para alterações complexas após a inicialização |
| 006 | LOC-001 — permitir esquiva somente no chão | Requisito aprovado, ainda não implementado |
| 007 | LOC-002 — reduzir a altura física do colisor ao agachar | Redução de velocidade já implementada; falta a altura |
| 008 | Refinar o estado `DODGE` durante a recuperação | Avaliar estado `RECOVERY` separado ou manutenção do comportamento atual |
| 009 | Avaliar a distância efetiva da esquiva | A distância nominal é 3,0; o deslocamento total inclui desaceleração |
| 010 | Consolidar o Game Design v1.1 integral | Contexto narrativo completo será disponibilizado em tarefa específica |
| 011 | Validar desempenho gráfico e meta de 30 FPS | Plataforma-alvo inclui hardware modesto (GPU integrada) |
| 012 | Configurar exportação Windows/Linux | Ainda não configurada |
| 013 | Validar o projeto em Linux | Nenhuma execução Linux realizada até agora |

## Fora de escopo até nova ordem

- Sistemas de gameplay avançados (furtividade, combate, transformação da realidade, inventário, salvamento, IA).
- Dependências externas, plugins ou GDExtensions.
- Commits ou pushes automáticos sem autorização explícita.
- Reorganização de pastas existentes apenas por convenção.
