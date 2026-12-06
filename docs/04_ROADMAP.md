# 04 — Roadmap

> **Legenda de status:** `CONFIRMADO` · `PROPOSTO` · `PENDENTE`.
> Itens `PROPOSTO` são sugestões técnicas aguardando validação — não são compromissos de escopo.
> Numeração operacional atualizada na TAREFA 006.2.2; conteúdos históricos preservados por reagrupamento.

---

## Concluído

| # | Tarefa | Status |
|---|---|---|
| 001 | Fundação do projeto (auditoria, estrutura, documentação, cena mínima, input) | `CONFIRMADO` |
| 002 | Protótipo 2.5D: personagem 2D em mundo 3D, câmera inclinada, movimento em 8 direções | `CONFIRMADO` |
| 002.1 | Consolidação do protótipo e validação automatizada | `CONFIRMADO` |
| 003 | Locomoção: corrida, agachamento, esquiva e máquina de estados | `CONFIRMADO` |
| 003.1 | Oito orientações visuais com espelhamento e histerese de 5° | `CONFIRMADO` |
| 003.2 | Correção do input de Shift/Ctrl, painel F3 e cooldown de esquiva | `CONFIRMADO` |
| 004 | Consolidação da documentação e preparação do Git | `CONFIRMADO` (`1d13af8`) |
| 005 | Inicialização do OpenSpec (v2.3.0, `spec-driven`) | `CONFIRMADO` (`07ce461`) |
| 006 | Diagnóstico do RTK e do roteamento gratuito (OpenCode) | `CONFIRMADO` |
| 006.1 | Configuração segura das ferramentas (RTK/router/modelos) no projeto | `CONFIRMADO` (D-029) |
| 006.2 | Consolidação integral do Game Design v1.1 | `CONFIRMADO` |
| 007.1 | LOC-001 — esquiva somente no chão (implementação, testes e validação manual) | `CONFIRMADO` |
| 007.2 | Arena de locomoção, correção geométrica das rampas e testes GUT | `CONFIRMADO` |
| 007.3 | Consolidação documental/OpenSpec da LOC-001 e preparação do versionamento | `CONFIRMADO` |

---

## Próximas Tarefas (sequência operacional — `PROPOSTO`, aguarda aprovação)

| # | Tarefa | Escopo / notas (conteúdo histórico preservado) |
|---|---|---|
| **007** | **Conclusão da locomoção via OpenSpec** | LOC-001 concluída em 007.1–007.3. Resta **LOC-002** (redução física da altura do colisor ao agachar). Inclui também refinamentos pendentes: estado `DODGE`/recuperação (antiga 009) e avaliação da distância efetiva da esquiva (antiga 010). |
| **008** | **Validação gráfica e desempenho** | Medir desempenho gráfico real (meta 30 FPS, GPU integrada), configurar exportação Windows/Linux e validar execução em Linux (conteúdo histórico das antigas 011–013). |
| **008.1** | **Padronização artística e atualização dos sprites do protagonista** | Pré-requisito para expansão visual; arte final humana (sem IA para arte final). |
| **009** | **Interação ambiental** | Empurrar/puxar/carregar/arremessar, alavancas, botões, esferas, coleta, esconderijos. |
| **010** | **Furtividade e percepção** | Cones de visão, audição, suspeita gradual, indicadores, alertas, patrulha/perseguição/fuga, navegação dinâmica. |
| **011** | **Transformação regional** | Esferas, alternância reversível, preservação de posição, adaptação de inimigos/ambiente, regras seguras (GDD §7). |
| **012** | **Combate ambiental** | Distração, armadilhas, derrubar estruturas, empurrar perigos, manipular água/fogo; confrontos com arcanjos em fases. |
| **013** | **Salvamento e checkpoints** | Checkpoints, save manual (reaparece onde salvou), persistência de estado do mundo. |
| **014** | **Diálogos e moralidade** | Diálogos/retratos, escolhas matar/poupar, rotas bondosa/cruel, consequências narrativas, leão/duplo corrompido. |
| **015** | **Inventário, comércio e progressão** | Inventário, moedas/comércio, itens de puzzle, colecionáveis, progressão por mecânicas (sem XP/níveis). |

---

## Fases de Produção (agrupadas — `PROPOSTO`)

| Fase | Conteúdo | Dependência |
|---|---|---|
| **A. Arte — base** | Sprites do protagonista (idle/walk/run/crouch/dodge/interações/impacto), tilesets/materiais base, paletas e direção artística | 008.1 |
| **B. Arte — mundo** | Biomas (floresta restaurada/corrompida, deserto, oceano/costa, céu/ilhas, ruínas/templo, aldeia), modelos 3D modulares, mapas/ambientes | A |
| **C. Arte — personagens/NPCs** | Leão, anjos comuns, arcanjos (candidatos desejados: Miguel/Gabriel/Rafael + outros pendentes), Deus, protagonista corrompido, NPCs humanos | A |
| **D. Arte — UI/VFX** | Interface medieval/religiosa, HUD, menus, inventário, diálogos, retratos, efeitos visuais/partículas/shaders | A |
| **E. Integração progressiva** | Sprites → AnimatedSprite3D/SpriteFrames; tilesets → materiais/meshes/cenas; montagem de níveis por capítulo; primeiro capítulo jogável (vertical slice) | A–D + 009–015 conforme sistema |
| **F. Expansão e lançamento** | Capítulos 2–N (lista definitiva pendente), otimização, exportação Windows/Linux, validação em hardware-alvo | E |

> Detalhes de assets: `docs/08_ART_DIRECTION.md`, `09_SPRITE_CHECKLIST.md`, `10_TILESET_CHECKLIST.md`, `11_COLOR_PALETTES.md`.

---

## Fora de Escopo Até Nova Ordem

- Sistemas avançados não listados (IA complexa além do definido, multiplayer etc.).
- Dependências externas/plugins/GDExtensions (exceto OpenCode/RTK/OpenSpec já integrados).
- Roteador próprio como requisito obrigatório para continuar o HERD.
- Commits/push automáticos sem autorização explícita.
- Reorganização de pastas por convenção.
- Arte final gerada por IA (proibido — apenas referências/programação).

## Observações

- 007 (LOC-002) é a próxima tarefa operacional (via OpenSpec). 008.1 pode ser preparada em paralelo por decisão do criador.
- Validação Windows/Linux preservada (fase 008/F). Produção artística completa preservada (fases A–D).
- Decisões de design não confirmadas não geram tarefas automáticas.