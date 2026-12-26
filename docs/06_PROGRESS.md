# 06 — Progresso (PROGRESS)

> **Legenda de status:** `CONFIRMADO` · `PROPOSTO` · `PENDENTE`.
> Registro das tarefas executadas e da auditoria correspondente.
> Atualizado após migração para Godot 4.8 Stable (18/12/2026).

---

## TAREFA 001 — Fundação do projeto — `CONFIRMADO` (concluída, com pendências listadas abaixo)

Data: 22/11/2026.

### A. Auditoria (Etapa A) — achados

| Item | Descoberta |
|---|---|
| Godot instalada | 4.6.2.stable.official (win64), executável em `OneDrive\Área de Trabalho\Godot_v4.6.2-stable_win64.exe` |
| Godot exigida | 4.6 (`config/features`) — compatível |
| Renderizador | Forward+; driver Windows `d3d12`; filtro de textura *nearest*; anisotropia 0 |
| Física | Jolt Physics 3D; camadas nomeadas 1 ambiente / 2 player / 3 inimigos / 4 interagíveis / 9 obj |
| Cena principal (antes) | `uid://bme2isrblupd3` = `res://Scenes/world_test.tscn` |
| Cenas existentes | `Scenes/world_test.tscn`, `Scenes/Player.tscn` |
| Scripts existentes | `Scripts/player.gd` (movimento básico com `ui_*`) |
| Assets existentes | `Assets/player/*.png` (5 spritesheets idle, 4 direções) + `.import` |
| Estrutura de pastas | Somente `Assets/`, `Scenes/`, `Scripts/` (caixa maiúscula) |
| Git | **Não havia repositório** (nenhum diretório `.git`) |
| Documentação | Apenas `AGENTS.md` + `.editorconfig`; nenhum `docs/` |
| Erros de importação/parsing (linha de base) | **Nenhum** — editor, execução da cena e parse do script retornaram exit 0 antes das alterações |
| Anomalia pré-existente | Transform de `Scenes/Player.tscn` → nó `Camera3D`: eixo Z com comprimento ≈ 59 (matriz não ortogonal). **Não alterado** (fora do escopo); ver D-006/Pendências |
| OneDrive | Projeto sincronizado via OneDrive (risco de locks no `.godot/`) — D-011 |

### B. Estrutura criada (Etapa B)

Pastas novas (subpastas das raízes existentes por causa do case-insensitive do Windows — D-004):

- `Assets/characters`, `Assets/environments`, `Assets/audio`, `Assets/ui`
- `Scenes/core`, `Scenes/characters`, `Scenes/levels`, `Scenes/enemies`, `Scenes/ui`
- `Scripts/core`, `Scripts/characters`, `Scripts/systems`, `Scripts/enemies`, `Scripts/interactions`
- `resources/`, `tests/`, `docs/`
- `.gitkeep` nas pastas vazias (preservação no Git)

Nenhum arquivo pré-existente foi movido, renomeado ou excluído.

### C. Documentação (Etapa C)

Criados em `docs/`: `00_GAME_VISION.md`, `01_GAME_DESIGN.md`, `02_TECHNICAL_ARCHITECTURE.md`, `03_SYSTEMS.md`, `04_ROADMAP.md`, `05_DECISIONS.md`, `06_PROGRESS.md` (este), `07_AI_HANDOFF.md`.

- **GDD v1.1 não localizado** → todas as decisões de design marcadas `PENDENTE`; estrutura criada aguardando importação (D-009).
- `AGENTS.md` preservado sem modificações.

### D. Configuração Godot (Etapa D)

- `Scenes/core/main.tscn` (novo): instância de `world_test.tscn` + geometria de referência (bloco, pilastro, laje, marcador, com colisão e materiais provisórios) + `OverviewCamera` inclinada.
- `project.godot`: `run/main_scene` → `res://Scenes/core/main.tscn`; seção `[input]` com `move_left/right/up/down` e `interact`.
- `Scenes/world_test.tscn`, `Scenes/Player.tscn` e `Scripts/player.gd`: **inalterados**.

### E. Git (Etapa E)

- `git init` local (branch `main`), **nenhum commit** (aguarda autorização — D-008).
- `.gitignore` criado (`.godot/`, binários de exportação, temporários/OS).

### F. Validação (Etapa F) — executada de fato

| # | Teste | Comando | Resultado |
|---|---|---|---|
| 1 | Importação/abertura no editor | `godot --headless --path . --editor --import --quit` | `PASS` (exit 0, sem erros) |
| 2 | Parse do script pré-existente | `godot --headless --path . --check-only -s res://Scripts/player.gd` | `PASS` (exit 0) |
| 3 | Execução da cena principal (antes das alterações) | `godot --headless --path . --quit-after 60` | `PASS` (exit 0) |
| 4 | Teste automatizado da fundação | `godot --headless --path . -s res://tests/validate_foundation.gd` | `PASS` — 29 verificações OK, exit 0 |
| 5 | Execução da cena principal (depois das alterações) | `godot --headless --path . --quit-after 90` | `PASS` (exit 0, sem erros/avisos) |
| 6 | Referências quebradas | coberto pelo teste 4 (carrega todas as cenas/scripts-chave) | `PASS` |
| 7 | Inspeção Git | `git status` | executado — ver Estado Git no relatório |

Limitações: **não foi possível validar visualmente** (janela/renderização) nem testar em Linux neste ambiente. Headless não verifica enquadramento da câmera, iluminação ou aparência dos materiais.

### Pendências que exigem decisão humana

1. Importar o GDD v1.1 (D-009) — **resolvido na TAREFA 006.2**.
2. Validar visualmente a câmera inclinada e a geometria de referência na janela do jogo.
3. Decidir o repasse de câmera para o player (D-006) e o destino da anomalia de escala em `Player/Camera3D` — **resolvido na TAREFA 002** (D-015).
4. Autorizar o primeiro commit (D-008) — **feito na TAREFA 004** (`1d13af8`).
5. Decisões D-004 (caixa das pastas), D-010 (limite de FPS — resolvido), D-011 (OneDrive).

---

## TAREFA 002 — GDD + protótipo de personagem 2D em mundo 3D — `CONFIRMADO` (implementação e validação concluídas; validação visual pendente)

Data: 24/11/2026.

### A. Etapa 1 — Importação do GDD

- `docs/GAME_DESIGN_V1.1_SOURCE.md` (ou variante) **não está no repositório** (busca `**/GAME_DESIGN*` sem resultados). Pendência D-009 reconfirmada; nenhum conteúdo de game design foi inferido ou alterado. `docs/01_GAME_DESIGN.md` permanece como estrutura de recebimento.

### B. Etapa 2 — Auditoria do personagem

| Item | Descoberta |
|---|---|
| Estado anterior | Implementação da TAREFA 002 já parcialmente presente (herança de sessão anterior não documentada): `player.gd` (8 direções com `move_*`), `player_visual.gd`, `follow_camera.gd`, `Player.tscn` com scripts, `OverviewCamera` já inativa, testes `validate_foundation.gd` (atualizado) e `validate_character_prototype.gd` |
| Anomalia da câmera | `Scenes/Player.tscn` → nó `Camera3D`: transform com eixo Z ≈ 59 (matriz não ortogonal, TAREFA 001). **Causa provável:** escala acidental aplicada ao nó no editor. **Corrigido:** o nó está com transform identidade e `follow_camera.gd` redefine posição global e `look_at` a cada frame (D-015) |
| Preservação | `world_test.tscn` intocado; geometria de referência da TAREFA 001 mantida; nenhum asset substituído; `OverviewCamera` mantida (inativa) |
| GDD | Ausente (ver Etapa 1) |

### C. Etapa 3–5 — Implementação (incremental, sobre a base existente)

- **Controlador** (`Scripts/player.gd`, `CharacterBody3D`): 8 direções via `Input.get_vector` (diagonal já normalizada), aceleração/desaceleração/gravidade/velocidade como `@export`, `move_toward(rate * delta)` para independência de taxa de quadros, movimento relativo ao plano horizontal da câmera (`camera_relative_movement`), sem salto. Estrutura aceita multiplicadores futuros de corrida/furtividade sem reescrita.
- **Visual** (`Scripts/player_visual.gd`, `AnimatedSprite3D`): separa apresentação de movimento; escolhe entre `down-idle`/`up-idle`/`right-idle` pelo eixo dominante do movimento **relativo à câmera**; esquerda = `flip_h`; mantém última direção parado. `pixel_size = 0.01875` (sprite 32×64 → 0,6 × 1,2 unidades, igual à caixa de colisão); sem billboard (evita inclinação artificial); sem deformação (escala do nó = 1).
- **Câmera** (`Scripts/follow_camera.gd`, `Camera3D`): seguimento suave exponencial (`1 - exp(-sharpness * delta)`), `distance`/`pitch_degrees`/`yaw_degrees`/`aim_height` exportados, sem mouse-look, snap inicial, `look_at` por frame. Conflito resolvido: câmera do Player é a única ativa; `OverviewCamera` preservada inativa (D-006).
- **Ambiente de teste** (`Scenes/core/main.tscn`): adicionadas 4 malhas visíveis (`WallNorthMesh`…`WallEastMesh`) às colisões de parede já existentes, para permitir verificação visual das colisões (D-014). Nenhuma outra cena alterada.

### D. Validação (Etapa 7) — executada de fato

| # | Teste | Comando | Resultado |
|---|---|---|---|
| 1 | Importação sem erros | `godot --headless --path . --editor --import --quit` | `PASS` (exit 0) |
| 2 | Parsing dos scripts | `--check-only -s` em `player.gd`, `player_visual.gd`, `follow_camera.gd`, `validate_character_prototype.gd` | `PASS` (exit 0 em todos) |
| 3 | Cena principal executa | `godot --headless --path . --quit-after 90` | `PASS` (exit 0, sem erros/avisos) |
| 4 | Teste da fundação | `-s res://tests/validate_foundation.gd` | `PASS` (exit 0; inclui: OverviewCamera inativa, câmera do Player ativa) |
| 5 | Teste do protótipo | `-s res://tests/validate_character_prototype.gd` | `PASS` (exit 0, ~45 verificações) |
| 6 | Conflito de câmeras | coberto por 4 e 5 | `PASS` — exatamente 1 câmera ativa |
| 7 | Inputs registrados | coberto por 4 e 5 | `PASS` — `move_*` com eventos (WASD + setas) |
| 8 | Taxa de quadros | coberto por 5 | `PASS` — velocidade 4.00 em 30 e 120 TPS; distância por tempo igual dentro da tolerância |
| 9 | Transformação da câmera | coberto por 5 | `PASS` — base global ortonormal na execução |
| 10 | Colisões/diagonal/orientação | coberto por 5 | `PASS` — parede x=2.45, obstáculo z=1.15, diagonal 4.00, 4 orientações corretas |

Limitações da validação:

- **Não foi possível inspeção visual** (janela/renderização indisponível neste ambiente). O headless não verifica enquadramento real, iluminação, legibilidade do pixel art nem aparência das paredes. A correção visual **não foi confirmada**.
- Não testado em Linux neste ambiente.
- `tests/_visual_probe_temp.gd` é uma sonda temporária (gera movimento automático sem foco de janela) para o teste manual visual — **remover após a validação visual** (requer autorização).

### E. Pendências antes da próxima tarefa

1. **Validação visual na janela do jogo** (etapa manual não executável aqui): enquadramento da câmera, legibilidade do sprite nas 4 direções, paredes/obstáculos visíveis.
2. ~~Remover `tests/_visual_probe_temp.gd` após o teste visual.~~ → resolvido na TAREFA 002.1 (D-017).
3. GDD v1.1 ausente (D-009) — **resolvido na TAREFA 006.2**.
4. Autorizar o primeiro commit (D-008) — **feito na TAREFA 004** (`1d13af8`).
5. Decisões abertas: D-004, D-011.

---

## TAREFA 002.1 — Consolidação do projeto — `CONFIRMADO` (validação automatizada aprovada; commit aguarda aprovação visual)

Data: 24/11/2026.

### A. Auditoria de posicionamento (Etapa 1)

| Nó | Papel | Comportamento |
|---|---|---|
| `WorldTest/Player` (raiz `Node3D`) | Agrupador de instância / ponto de spawn (fixado em `(0, 0.75, 0)` em `world_test.tscn`) | **Fica parada** após o movimento — `move_and_slide()` não a afeta |
| `WorldTest/Player/CharacterBody3D` | **Posição canônica do protagonista** (controlador `player.gd`) | Move-se, colide, é alvo da câmera (`target_path`) e pai do sprite |

- Riscos identificados para sistemas futuros: leitura de posição na raiz retorna spawn obsoleta; caminho de câmera relativo (`../CharacterBody3D`) é sensível a renomeação de nó; teleporte via raiz funciona (o corpo é filho), mas leitura via raiz não. **Sem refatoração**: câmera, testes e visual já usam o corpo — nenhuma inconsistência atual comprovada (D-016).

### B. Relação câmera ↔ sprite (Etapa 2)

- Câmera: `yaw_degrees = 0`, `pitch_degrees = 35`, `distance = 7` → posicionada em `+Z` atrás do personagem, olhando para `-Z`. `AnimatedSprite3D` sem billboard, quadro voltado para `+Z` → frontal em relação à câmera.
- Direções visuais derivam do movimento **relativo à base da câmera** (testadas programaticamente: `move_up`→`up-idle`, `move_down`→`down-idle`, `move_right`→`right-idle`, `move_left`→`right-idle`+`flip_h`).
- **Sucesso visual NÃO declarado**: a verificação acima é lógica/programática; enquadramento e legibilidade dependem de teste na janela (pendente).

### C. Referências de cenas/scripts (Etapa 3)

- Importação e carregamento de `main.tscn`, `world_test.tscn`, `Player.tscn` e dos 3 scripts: válidos (testes da Seção E).

### D. GDD e limpeza (Etapas 4, 5, 8)

- `docs/GAME_DESIGN_V1.1_SOURCE.md` (busca `**/GAME_DESIGN*`): **não encontrado** → pendência D-009 mantida até TAREFA 006.2.
- `tests/_visual_probe_temp.gd` + `.uid` **removidos** (temporário, sem dependentes, sem funcionalidade necessária — D-017).
- `.gitignore` revisado: cobre `.godot/`, `exports/`, binários, temporários e `*.log`.
- Auditoria de repositório: nenhum arquivo temporário órfão; **maior arquivo = 19,4 KB** (`validate_character_prototype.gd`); nenhum padrão de credencial/token encontrado.
- Caixa das pastas (`Assets/`, `Scenes/`, `Scripts/`) preservada; `max_fps` não definido (meta de 30 FPS sem travar — D-010).

### E. Validação (Etapa 9) — executada de fato

| # | Teste | Resultado |
|---|---|---|
| 1 | `--headless --path . --editor --import --quit` | `PASS` (exit 0) |
| 2 | `--check-only -s` em `player.gd`, `player_visual.gd`, `follow_camera.gd` | `PASS` (exit 0 em todos) |
| 3 | `--headless --path . --quit-after 90` (inicialização da cena principal) | `PASS` (exit 0, sem erros/avisos) |
| 4 | `-s res://tests/validate_foundation.gd` | `PASS` (exit 0) |
| 5 | `-s res://tests/validate_character_prototype.gd` | `PASS` (exit 0, ~45 verificações) |

Limitação: **inspeção visual ainda não realizada** (headless não renderiza janela).

### F. Git (Etapa 10)

- Índice preparado (`git add -A` respeitando `.gitignore`); **commit NÃO criado** — aguarda aprovação visual do criador + autorização explícita (D-008).

---

## TAREFA 003 — Locomoção (corrida, agachamento, esquiva) — `CONFIRMADO` (registro em 05/12/2026)

- **Controlador** (`Scripts/player.gd`): enum `MovementState` (IDLE, WALK, RUN, CROUCH, DODGE), multiplicadores `run_speed_multiplier` / `crouch_speed_multiplier`, acelerações específicas opcionais, esquiva com direção, timers de fase ativa e recuperação, prioridade agachamento > corrida.
- **Corrida** (Shift): 6,8 u/s. **Agachamento** (Ctrl): 2,0 u/s. **Caminhada**: 4,0 u/s. **Esquiva** (Espaço): 3,0 unidades nominais, 0,35 s ativos, 0,20 s de recuperação, sem invulnerabilidade.
- **Sem salto**: nenhuma ação `jump`; gravidade apenas mantém o corpo no chão.
- Validação: `tests/validate_locomotion.gd` (criado e ampliado) + validação manual do criador.

---

## TAREFA 003.1 — Oito orientações visuais — `CONFIRMADO` (registro em 05/12/2026)

- `Scripts/player_visual.gd`: substituído o mapeamento por eixo dominante (4 direções) por **oito setores angulares de 45°**, com **histerese de 5°** e espelhamento horizontal para `down-left`, `left` e `up-left`.
- Corrigida a alternância involuntária entre cardinais em movimentos diagonais.
- Testes adicionados: mapeamento cardinal/diagonal, espelhamento, transições intencionais, estabilidade em múltiplos passos, histerese, diagonais em RUN/CROUCH/DODGE, preservação da direção ao parar e ausência de reinício indevido da animação.
- Validação manual das oito orientações: **aprovada** pelo criador.

---

## TAREFA 003.2 — Input, painel F3 e cooldown — `CONFIRMADO` (registro em 05/12/2026)

- **Causa raiz do defeito de Shift/Ctrl**: `InputEventKey::action_match` (Godot 4.6) exige que o evento pressionado contenha todos os modificadores gravados. No Windows, o evento da própria tecla Shift/Ctrl chega sem o seu modificador; como `sprint`/`crouch` exigiam `shift_pressed`/`ctrl_pressed`, a ação nunca ativava. Corrigido em `project.godot` (vínculo apenas pela tecla física).
- **Painel F3** (`Scripts/debug/debug_overlay.gd`): oculto por padrão, somente em `OS.is_debug_build()`, atualização a cada 0,2 s, sem capturar mouse/input. Exibe estado, velocidade efetiva/alvo, contato com o chão, Shift/Ctrl/Espaço físicos, ações, disponibilidade e cooldown da esquiva.
- **Cooldown** (LOC-004): 1,5 s a partir do fim da fase ativa, incluindo a recuperação; tentativas rejeitadas não reiniciam, não estendem e não entram em fila; segurar Espaço não dispara nova esquiva. Intervalo total medido ≈ 1,88 s (esperado ≈ 1,85 s).
- Testes: +50 verificações de locomoção (117 → 167).

### Validação consolidada

| Validador | Verificações | Exit |
|---|---:|---:|
| `tests/validate_foundation.gd` | 28 | 0 |
| `tests/validate_character_prototype.gd` | 42 | 0 |
| `tests/validate_locomotion.gd` | 167 | 0 |
| **Total** | **237** | — |

### Validação manual do criador (registrada)

Aprovados: caminhada; ativação de Shift antes e depois de WASD; agachamento; ativação de Ctrl antes e depois de WASD; prioridade do agachamento; bloqueio de spam de esquiva; bloqueio de esquiva automática ao segurar Espaço; movimentação durante o cooldown; nova esquiva após o cooldown; painel F3; oito orientações visuais.

**Não medido manualmente**: a velocidade exata da corrida (validada apenas por teste automatizado). O funcionamento geral foi considerado satisfatório pelo criador.

---

## TAREFA 004 — Consolidação de documentação e preparação do Git — `CONFIRMADO` (05/12/2026)

- Documentos `02`, `03`, `04`, `05`, `06` e `07` atualizados com o estado real do projeto.
- `00_GAME_VISION.md` e `01_GAME_DESIGN.md` receberam apenas notas de status; o conteúdo de design existente foi preservado. A consolidação integral do Game Design v1.1 continua em tarefa específica (**resolvida na TAREFA 006.2**).
- `.gitignore` recebeu regras específicas para `test_output.txt` e `tests/debug_test*.gd` (e `.uid`), sem ignorar validadores oficiais, o painel F3 ou `*.uid` de forma genérica.
- Artefatos temporários preservados fisicamente, não versionados.
- `git diff --check` limpo após remover linha em branco no fim de `Scenes/core/main.tscn`.
- **Commit criado e publicado**: `1d13af8` (`feat: consolidate player locomotion and project documentation`).

### Estado do Git

- Branch `main`; HEAD `1d13af8`; `origin/main` também em `1d13af8`.
- Novos arquivos versionados: `Scripts/debug/debug_overlay.gd` (+ `.uid`), `tests/validate_locomotion.gd` (+ `.uid`).

### Limitações conhecidas

- Headless não valida renderização, enquadramento, legibilidade do pixel art nem desempenho gráfico.
- Nenhuma execução em Linux até o momento.
- LOC-001, redução física de altura (LOC-002), refinamento do estado de recuperação e avaliação da distância efetiva da esquiva permanecem pendentes.

---

## TAREFA 005 — Inicialização do OpenSpec — `CONFIRMADO` (05/12/2026)

- OpenSpec **2.3.0** inicializado na raiz do repositório com `openspec init --tools opencode --scope project --no-copilot-cloud --no-animation`.
- Esquema **spec-driven** (único disponível na instalação). Estrutura criada: `openspec/specs/`, `openspec/changes/` e `openspec/changes/archive/`.
- Integração com OpenCode: 7 skills em `.agents/skills/` (escopo de projeto). `AGENTS.md` preservado sem alterações (hash SHA-256 idêntico antes/depois).
- `openspec/config.yaml`: `schema: spec-driven` e `context` compacto — Godot 4.6/GDScript, ambientes 3D com personagens 2D, Windows/Linux, 30 FPS, hardware modesto, desenvolvimento incremental, sem salto, arte final humana, modelos gratuitos, testes automatizados e manuais, `docs/` como fonte de requisitos.
- Nenhum script de gameplay, cena, recurso artístico ou configuração global foi alterado. Nenhuma proposta fictícia criada.
- Verificações: `openspec doctor` exit 0; `openspec list` e `openspec list --specs` sem itens; YAML do config validado; `git diff --check` limpo.
- Skills disponíveis: `openspec`, `openspec-propose`, `openspec-explore`, `openspec-apply-change`, `openspec-update-change`, `openspec-sync-specs`, `openspec-archive-change`. `openspec-verify-change` **não instalada** (perfil `core`).
- Commit/publicação: `07ce461` (`chore: initialize OpenSpec development workflow`) — push confirmado em `origin/main`.

---

## TAREFA 006 — Diagnóstico do RTK e do roteamento gratuito — `CONFIRMADO` (investigativa, 05/12/2026)

- Diagnóstico somente leitura (sem alterações de código/config/global). Ferramentas: OpenCode `v2.4.5`, RTK `1.3.0`, Ollama `0.40.19`, OpenSpec `2.3.0`.
- OpenCode: 9 integrações `stored` (GitHub Copilot, Google, Groq, Nvidia, Ollama Cloud, OpenAI, OpenCode Personal, OpenRouter, Vercel AI Gateway). Modelos `ollama/*` locais também visíveis.
- Causa provável/comprovada do fallback não alternar para outros provedores: `opencode-free-model-router` (plugin local global) suporta apenas `opencode` (Zen) e `opencode-go`; não roteia Groq/Nvidia/OpenRouter/GitHub Copilot/Google/Ollama. Failover 429/rate-limit/quota existe, mas só dentro da cadeia Zen/Go.
- RTK: integrado ao OpenCode via plugin local (`~/.config/opencode/plugins/rtk.ts`) + hook `rtk hook opencode` (rewrite comprovado em teste não destrutivo). Economia histórica observada: 17,3% (`rtk gain`), sem garantia de economia total.
- Ollama local disponível com 7 modelos pequenos; adequação para agentes/tool-calling não comprovada nesta sessão.

---

## TAREFA 006.1 — Configuração segura das ferramentas (projeto HERD) — `CONFIRMADO` (05/12/2026)

- Configuração de projeto criada: `.opencode/free-model-router.json` com `{"mode":"off"}` (mecanismo suportado pelo plugin; escopo de projeto). Objetivo: desabilitar roteamento automático do plugin no HERD.
- Precedência (evidência no código do plugin): política do projeto lida por sessão; `mode` permanece no escopo do projeto (global não sobrescreve `mode`); session mode `/free on|off|auto` é estado em memória. `OPENCODE_FREE_ROUTER_GLOBAL_CONFIG` pode alterar caminho do config global (não usado).
- Nenhuma configuração global, plugin ou autenticação foi alterada. Nenhum modelo baixado. Nenhuma inferência paga executada.
- Política operacional (provisória): seleção manual apenas de modelos gratuitos aprovados; ao atingir limite, trocar manualmente para outro aprovado ou interromper; sem fallback pago sem autorização.
- Limitação: `mode: "off"` no plugin **não** impede seleção manual de modelo pago no OpenCode nem cobre modelos auxiliares/subagentes/caminhos fora do plugin. Segurança financeira absoluta não é tecnicamente garantida por esta configuração.

---

## TAREFA 006.2 — Consolidação integral do Game Design v1.1 — `CONFIRMADO` (05/12/2026)

### Documentos criados
- `docs/08_ART_DIRECTION.md` — direção visual, identidade, regras de produção, parâmetros pendentes
- `docs/09_SPRITE_CHECKLIST.md` — checklist detalhado de sprites por personagem/tipo com checkboxes, classificação (obrigatório/candidato/dependente), 8 direções do protagonista (5 desenhadas + 3 espelhadas)
- `docs/10_TILESET_CHECKLIST.md` — checklist de tilesets, materiais, meshes 3D modulares, biomas, mapas, variações transformadas; diferencia sprites 2D, texturas, meshes, cenas
- `docs/11_COLOR_PALETTES.md` — paletas por bioma/tema (códigos HEX do `sprites.md`), todas marcadas como `SUGESTÃO` sujeitas a aprovação

### Documentos atualizados
- `docs/00_GAME_VISION.md` — visão geral consolidada
- `docs/01_GAME_DESIGN.md` — narrativa e mecânicas confirmadas (substitui pacote de contextualização)
- `docs/02_TECHNICAL_ARCHITECTURE.md` — arquitetura existente, restrições, decisões, pendências técnicas
- `docs/03_SYSTEMS.md` — catálogo de sistemas implementados (`IMPLEMENTADO`) e previstos (`PENDENTE_IMPL`) com estados detalhados
- `docs/04_ROADMAP.md` — tarefas concluídas, próximas candidatas, produção artística, integração sistemas, capítulo jogável
- `docs/05_DECISIONS.md` — decisões D-001 a D-026, LOC-001 a LOC-004, contradições identificadas, pendências de decisão
- `docs/06_PROGRESS.md` — este documento (atualizado com TAREFA 006.2)
- `docs/07_AI_HANDOFF.md` — estado compacto atualizado

### Auditoria de completude
- Nenhuma decisão confirmada relevante perdida (transferidas do GDD v1.1 para documentos especializados).
- Nenhuma sugestão promovida indevidamente (checklist artístico = `CANDIDATO`/`DEPENDENTE`).
- Nenhum estado técnico antigo substituiu estado atual (HEAD `c8c63f9` sincronizado).
- Nenhuma contradição resolvida silenciosamente (tabela de contradições em `05_DECISIONS.md`).
- Nenhuma funcionalidade pendente marcada como implementada (estados `IMPLEMENTADO` vs `PENDENTE_IMPL` claros).
- Checklist artístico preservado (`sprites.md` na raiz mantido como histórico).
- Paletas preservadas (`11_COLOR_PALETTES.md`).
- Roadmap atualizado com tarefas de produção artística e integração.
- Referências entre documentos válidas.
- UTF-8 válido, sem mojibake.
- `git diff --check` limpo.
- `openspec doctor` OK.
- Nenhuma alteração em gameplay.
- Nenhuma credencial exposta.

### Commit base (na conclusão da TAREFA 006.1)
- HEAD local/remoto na época: `c8c63f9` (`chore: configure manual free model selection and document tooling`)
- Working tree limpa após commit da TAREFA 006.1.

---

## TAREFA 007.1–007.3 - LOC-001, arena de testes e consolidação - `CONFIRMADO` (06/12/2026)

- LOC-001 implementada: esquiva só inicia com contato válido de chão; tentativas no ar são rejeitadas sem efeitos colaterais.
- Caso H (Alternativa A): esquiva iniciada no chão continua ao cruzar borda; gravidade, recuperação e cooldown preservados; sem nova esquiva no ar.
- Validação manual da terceira rodada aprovada pelo usuário (F3 em queda, aterrissagem, cooldown, rampa e borda).
- Arena de testes: `Scenes/debug/locomotion_test_arena.tscn` (F6), diagnóstico F3.
- Rampas da arena: `Scripts/debug/ramp_geometry.gd`, infraestrutura de teste (não padrão definitivo de mapas).
- Testes: 333/333 verificações nos quatro validadores + 5 testes GUT (115 asserções).
- OpenSpec: `restrict-dodge-to-ground` validada, sincronizada em `openspec/specs/player-dodge/spec.md` e arquivada.
- Git: `main` em `154882f`; alterações pendentes de commit/push autorizado.

---

## TAREFA 007.5 — LOC-002 agachamento físico — `CONFIRMADO` (automatizado + validação manual aprovada pelo usuário, 16/12/2026)

### Implementação (estado real no working tree; sem commit/push)
- `Scripts/player.gd`: postura física de agachamento (LOC-002). Colisor em pé 1,2 m / agachado 0,9 m (Decisão A), largura/profundidade 0,6. Transição instantânea no mesmo frame de física (B). `BoxShape3D` separado por instância (sem mutar recurso compartilhado); nó `CollisionShape3D` preservado; pés ancorados (bottom constante).
- Estado lógico (`MovementState`) separado da postura física (H). API somente leitura: `is_physically_crouched()`, `is_forced_crouched()`, `get_collider_height()`.
- Regras C/D: soltar Ctrl sob obstáculo baixo mantém agachado (stay, sem overlap/teleporte); ao recuperar espaço levanta automaticamente se Ctrl não estiver pressionado (auto). Verificação por `PhysicsDirectSpaceState3D.intersect_shape` com sonda de headroom reutilizada (máscara do corpo, exclui RID próprio).
- Regras E/F/G: esquiva permitida agachado se LOC-001 satisfeita (E); durante esquiva mantém postura atual (F); queda/aterrissagem mantêm postura e reavaliam no chão (G). Sem alterar gravidade, sem invulnerabilidade, LOC-001/003/004 preservadas.
- `Scripts/debug/debug_overlay.gd`: F3 exibe altura do colisor, agachado físico e forçado.
- `Scenes/debug/locomotion_test_arena.tscn`: `CrouchGate` adicionado (infraestrutura de teste), posição local `(-8, 0, 5)`, vão livre 1,0 m (base 0, topo do vão 1,0), barra baixa em y=1,25 (altura 0,5) — bloqueia em pé (1,2) e permite agachado (0,9). Não é padrão de mapa.
- `tests/gut/test_loc002_crouch.gd` (+ `.uid`): 9 testes comportamentais/estruturais LOC-002.

### Decisões A–H (significados preservados)
- A=0.9 m, B=instant, C=stay, D=auto, E=allow, F=keep, G=keep, H=separate (detalhe em `docs/05_DECISIONS.md` D-034 e `openspec/changes/implement-physical-crouch/design.md`).

### Validação automatizada (evidência reportada pelo usuário; não reexecutada nesta etapa final)
- GUT: **14/14 testes, 200 assertions**.
- Testes LOC-002: **9/9, 85 assertions**.
- Quatro validadores: **aprovados** (regressão de referência 333/333 verificações, conforme docs/estado anterior).
- OpenSpec: `openspec validate implement-physical-crouch --json` **válido** (revalidado nesta etapa final).
- `git diff --check`: **aprovado**.

### Validação manual
- **Aprovada pelo usuário** (2026-12-16): agachar/levantar, passagem sob `CrouchGate` agachado e bloqueio em pé, soltar Ctrl sob obstáculo (stay) e levantar ao sair (auto), rampa agachado, esquiva agachada, queda/aterrissagem agachado, conferência do F3/input real.

### Limitações / pendências
- `gdformat`/`gdlint`: **indisponíveis no ambiente** (limitação registrada; não executados).
- Change OpenSpec arquivada nesta finalização (ver commit/histórico).

---

## Migração Godot 4.6.2 → 4.8 Stable — `CONFIRMADO` (18/12/2026)

### Escopo e preservação
- Migração de compatibilidade para Godot 4.8 Stable (`4.8.stable.official.6b1d9928d`, win64), validada em headless com binário em `C:\Users\felip\AppData\Local\Temp\opencode\godot48\`; Godot 4.6.2 mantida instalada.
- Nenhuma cena, script, recurso, shader, textura, tileset ou configuração foi recriado, removido ou substituído; sem commit/push; alterações preexistentes do working tree preservadas (inclusive `project.godot` com `res://addons/godot_mcp/plugin.cfg` habilitado e não rastreados `.opencode/skills/`, `addons/godot_mcp/`, `opencode.json`).
- Godot 4.8, ao abrir/importar com editor, reescreveu automaticamente cenas, `.import` e arquivos do addon GUT (incluindo `check_for_update.tscn`) com normalização de serialização/UIDs; essas alterações não eram necessárias e foram revertidas, mantendo o diff mínimo e o GUT 9.6.1 intacto.

### Alterações aplicadas
- `project.godot`: `config/features` `"4.6"` → `"4.8"` (diff de 2 linhas, incluindo a linha pré-existente de plugins).
- `Scripts/player.gd`: `_has_stand_clearance()` migrada de `PhysicsDirectSpaceState3D.intersect_shape(_headroom_query, 1)` para `intersect_shape_into(_headroom_query, _headroom_result)`, com `PhysicsIntersectShapeResult3D` criado em `_setup_crouch_shapes()` e reutilizado (`max_intersections = 1`). `exclude = [get_rid()]` configurado uma vez no setup da query reutilizada. Mesma semântica (true = há colisão → não pode levantar); elimina alocação de `Array`/`Dictionary` por passo de física na sonda. API exclusiva 4.8+ (D-035).
- Documentação atualizada: `docs/02_TECHNICAL_ARCHITECTURE.md`, `docs/05_DECISIONS.md` (D-001, D-035, D-036 e pendências), `docs/06_PROGRESS.md`, `docs/07_AI_HANDOFF.md`, `openspec/config.yaml` (contexto para Godot 4.8).

### Validação na Godot 4.8 (todas exit 0)
| Verificação | Resultado |
|---|---|
| `--version` | `4.8.stable.official.6b1d9928d` |
| `--check-only` scripts do jogo (`player.gd`, `player_visual.gd`, `follow_camera.gd`, `debug_overlay.gd`, `ramp_geometry.gd`) e `addons/godot_mcp/godot_mcp.gd` | PASSOU, sem erros de parse |
| `validate_foundation.gd` | 28/28 |
| `validate_character_prototype.gd` | 42/42 |
| `validate_locomotion.gd` | 210/210 |
| `validate_ramp_geometry.gd` | 53/53 |
| Total dos validadores | 333/333 |
| GUT `test_loc002_crouch.gd` | 9/9 testes, 85 asserções |
| GUT `test_locomotion_arena.gd` | 5/5 testes, 115 asserções |
| Total GUT | 14/14 testes, 200 asserções |
| Cena principal `--headless --quit-after 90` | 90 quadros sem erros/avisos |
| Editor `--headless --editor --quit` | exit 0; porém plugin GUT 9.6.1 gera `ERROR: Window 0 spawned at invalid position` (`gut_plugin.gd:39`) ao tentar abrir o diálogo de atualização em headless |

Todas as validações foram repetidas após a alteração de `player.gd` e após reverter as normalizações automáticas. Limitação: headless não valida imagem, enquadramento, FPS, teclado físico real nem Linux/Vulkan; `gdformat`/`gdlint` seguem indisponíveis.

### Plugins
- **GUT 9.6.1**: funcional via CLI na 4.8 (14/14, 200 asserções), mas `addons/gut/versions.json` declara suporte até `4.6.999`; a CLI e o plugin emitem aviso recomendando GUT 9.7.1 (suporte `4.7`–`4.99`). Em editor headless o popup de atualização gera erro de janela. Addon não foi atualizado/substituído (D-036; aguarda autorização).
- **Godot Editor MCP `2026.12.11`**: `godot_mcp.gd` passa `--check-only`; plugin carregou no editor/importação 4.8 sem erros observados (usa `EditorDock`/`add_dock()` em 4.6+ com fallback legado). Handlers usam `ClassDB.can_instantiate` (mudança 4.8: não considera mais scripts com `class_name`); não foi observado erro, mas a bridge WebSocket com o servidor MCP (`uvx godot-editor-mcp`) não foi exercitada nesta validação. Sem alterações no addon.

### Oportunidades 4.8 avaliadas
| Recurso 4.8 | Implementação atual / caso de uso | Decisão |
|---|---|---|
| `PhysicsDirectSpaceState3D.intersect_shape_into()` / `PhysicsIntersectShapeResult3D` | Sonda de headroom em `player.gd` (LOC-002) | **Adotado** (D-035): elimina alocação por passo; validado por 9 testes GUT LOC-002 + validadores |
| Contact shadows em tela | Forward+; personagem 2D em 3D | **Não adotado / PROPOSTO**: pode melhorar ancoragem visual, mas altera aparência e desempenho em GPU integrada; exige validação visual e autorização |
| `Trail3D` | Sem trilhas/rastro no protótipo | Não adotado (sem caso de uso) |
| `AnimationNodeObservers` / Makima | Projeto usa `AnimatedSprite3D`/`SpriteFrames`, não `AnimationTree` | Não adotado (sem caso de uso) |
| Texture streaming (Forward+/Mobile) | 5 spritesheets pequenas em pixel art; `nearest` | Não adotado (sem ganho real; complexidade/VRAM desproporcionais) |
| `RigidBody.get_velocity_at_position()` | Nenhum `RigidBody` no protótipo | Não adotado (sem caso de uso) |
| `ui_toggle_fullscreen` nativa (Alt+Enter) | Não havia fullscreen custom no projeto | Sem conflito; nenhuma ação necessária |
| Normalização/upgrade automático do editor 4.8 | Cenas/imports/GUT reescritos ao abrir no editor | Revertido para manter diff mínimo; será reaplicado pelo editor quando o projeto for aberto/salvo em 4.8 |

---

## Estado Atual da Implementação (resumo)

| Sistema | Estado | Verificações |
|---|---|---|
| Engine | Godot 4.8 (`config/features`); 4.6.2 preservada instalada | `CONFIRMADO` (18/12/2026) |
| Fundação (cena, input, recursos) | `IMPLEMENTADO` | 28 |
| Protótipo personagem 2D/3D | `IMPLEMENTADO` | 42 |
| Locomoção (8 dir, corrida, agachamento, esquiva, cooldown, F3, LOC-001, LOC-002 físico) | `IMPLEMENTADO` | 210 (locomoção) |
| Rampas da arena de locomoção | `IMPLEMENTADO` | 53 |
| **Total dos validadores** | — | **333** |
| Testes GUT (14 testes) | `IMPLEMENTADO` | 200 asserções (LOC-002: 9/85) |
| Furtividade | `PENDENTE_IMPL` | — |
| Combate ambiental | `PENDENTE_IMPL` | — |
| Transformação regional | `PENDENTE_IMPL` | — |
| Inventário, salvamento, NPCs, inimigos | `PENDENTE_IMPL` | — |
| Moralidade, desfechos, chefes | `PENDENTE_IMPL` | — |

---

## Próximas Tarefas Imediatas (ver `04_ROADMAP.md`)

1. **TAREFA 008** — desempenho gráfico, exportação Windows/Linux e validação Linux
2. **TAREFA 008.1** — padronização artística e integração dos sprites do protagonista
3. Refinamento do estado `DODGE` durante recuperação
4. Avaliação da distância efetiva da esquiva
5. Decidir sobre atualização do GUT 9.6.1 → 9.7.1 (suporte oficial 4.8; addon mantido intacto até autorização) e validar a bridge do Godot Editor MCP com servidor ativo


---

## 26/12/2026 - Arena de locomocao recriada e IA do inimigo corrigida
- Restaurados do HEAD `Scripts/debug/debug_overlay.gd` e `Scripts/debug/ramp_geometry.gd` (ferramentas de teste apagadas por engano); `Scenes/debug/locomotion_test_arena.tscn` limpa (nos orfaos removidos).
- IA reescrita em `Scripts/enemies/` (controlador + estados; camada 3/mascara 11; `DetectionZone` camada 0/mascara 2; visao 5 Hz com raycast incluindo a camada do alvo; gravidade e `move_and_slide()` centralizados). `Enemy.tscn` e `enemy_test_arena.tscn` consertados.
- GUT recriado `tests/gut/test_enemy_ai.gd` (10 testes). Resultado: `gd_check` 21 scripts/0 erros; GUT **15/15, 183 assercoes**; smoke das 3 cenas rc=0. Sem commit.
- Pendente: cena principal (`run/main_scene` ausente), UI/save, geradores debug untracked, demais testes apagados (nao restaurados).


---

## 26/12/2026 - Cena principal: tela de inicio crua (texto e botoes)
- `Scenes/core/main.tscn` recriada: Control full rect -> CenterContainer -> VBoxContainer com Labels HERD/The Harvest e botoes Iniciar/Continuar/Opcoes/Creditos/Sair (sem assets, icones ou background). `Scripts/UI/menu.gd` reescrito (lookup seguro, Continue via GameManager.has_save_data(), foco inicial). `run/main_scene="res://Scenes/core/main.tscn"` em `project.godot`.
- Novo `tests/gut/test_main_menu.gd` (3 testes). Resultado: `gd_check` 22 scripts/0 erros; GUT **18/18, 207 assercoes**; smoke da cena e root smoke rc=0. Validacao visual/input manual pendente. Sem commit.


---

## 26/12/2026 - Atualizacao de design aprovada (anjos, caderno/save, dano, rotas, climb_box)
- Decisoes do criador registradas em `docs/05_DECISIONS.md` (D-038 a D-042): anjos comuns basicos distribuidos com pontos de patrulha definidos e atordoar/matar conforme rota; defesa mista B (pacifista: aparar/contra-ataque curto, empurra e foge quando capturado) + C (genocida: mata quando capturado); caderno de save com capitulo "desenhado", animacao de save, codex de anjos/NPCs liberado por exploracao/conversa e notificacao no canto superior direito; dano ate a morte com retorno ao checkpoint salvo mais recente (anjos, NPCs maldosos, animais etc.), cura com bandagens etc. e mochila; `climb_box` aprovado com affordance visivel que nao conflite com fuga/desafios.
- Documentos atualizados: `00_GAME_VISION.md`, `01_GAME_DESIGN.md`, `02_TECHNICAL_ARCHITECTURE.md`, `03_SYSTEMS.md` (novas secoes 2.10/2.11; 2.12 Infraestrutura), `04_ROADMAP.md`, `05_DECISIONS.md`, `08_ART_DIRECTION.md`, `09_SPRITE_CHECKLIST.md`, `docs/art/SPRITE_CHECKLIST.md`, `docs/art/sprites.md`, `07_AI_HANDOFF.md`.
- Novos assets/anims de sprite documentados (todos pendentes): protagonista `defend`, `shove`, `counter`, `stun`, `attack_knife`, `grabbed`, `struggle`, `climb_box`, `use_bandage`, `use_notebook`; anjo comum `stunned`, `grab`; UI de caderno/codex/notificacao/mochila/bandagem/affordance.
- Esclarecimento do criador (D-043): o save manual (caderno) NAO cria checkpoint; salva apenas o personagem no local exato onde estava para o jogador voltar ao sair e reentrar no jogo. Checkpoints sao pontos especificos e fixos do cenario, usados no respawn apos a morte. Contradicao marcada como RESOLVIDO em `05_DECISIONS.md`; textos de 00/01/02/03/04 atualizados.
- Esta etapa nao alterou codigo; sem testes executados (documentacao). Commits e push das tarefas pendentes realizados (ver git log).
