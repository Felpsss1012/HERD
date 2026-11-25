# 04 — Roadmap

> **Legenda de status:** `CONFIRMADO` · `PROPOSTO` · `PENDENTE`.
> Itens marcados `PROPOSTO` são sugestões técnicas aguardando validação do criador — não são compromissos de escopo.

## Concluído

| # | Tarefa | Status |
|---|---|---|
| 001 | Fundação do projeto (auditoria, estrutura, documentação, cena mínima, input, Git) | `CONFIRMADO` — concluída (ver `06_PROGRESS.md`) |

## Próximas tarefas candidatas (`PROPOSTO` — ordem sugerida, aguarda aprovação)

| # | Tarefa | Justificativa |
|---|---|---|
| 002 | Importar o GDD v1.1 para `docs/` e transcrever decisões | Desbloqueia toda a documentação de design (hoje `PENDENTE`) |
| 003 | Definir e implementar o repasse de câmera (OverviewCamera → câmera do player) e validação visual da cena | Hoje a câmera do player está inativa por decisão provisória (D-006) |
| 004 | Validação em Linux (renderização, caminhos, caixa de diretórios) | Plataforma-alvo declarada; nenhuma execução Linux realizada ainda |
| 005 | Ajustar `Scripts/player.gd` para as ações `move_*` (opcional) | Unificar input; hoje usa `ui_*` (pré-existente, não alterado) |
| 006 | Decisão sobre normalização de caixa das pastas (`Assets/` → `assets/`) | Só com verificação de referências (D-004) |

## Fora de escopo até nova ordem

- Sistemas de gameplay avançados (furtividade, combate, transformação da realidade, inventário, salvamento, IA).
- Dependências externas, plugins ou GDExtensions.
- Commits automáticos, push ou repositórios remotos.
