# 02 — Arquitetura Técnica

> **Legenda de status:** `CONFIRMADO` · `PROPOSTO` · `PENDENTE`.
> Estado após TAREFA 006.2: consolidação documental; nenhuma alteração de código.

---

## 1. Engine e Versão

| Item | Valor | Status |
|---|---|---|
| Versão exigida pelo projeto | 4.6 (`config/features=PackedStringArray("4.6", "Forward Plus")`) | `CONFIRMADO` (`project.godot`) |
| Versão instalada no ambiente | Godot 4.6.2.stable.official (win64) | `CONFIRMADO` (auditoria TAREFA 001) |

Compatível: a 4.6.2 é patch da mesma minor exigida.

---

## 2. Renderização e Gráficos

| Item | Valor | Status |
|---|---|---|
| Renderizador | Forward+ | `CONFIRMADO` |
| Driver de renderização (Windows) | `d3d12` | `CONFIRMADO` |
| Driver no Linux | Padrão da Godot (Vulkan) | `PENDENTE` — validar em máquina Linux |
| Filtro de textura padrão | Nearest (`default_texture_filter=0`) — adequado a pixel art | `CONFIRMADO` |
| Filtro anisotrópico | 0 (desativado) | `CONFIRMADO` |
| Janela | Sem borda; stretch `canvas_items` com escala inteira | `CONFIRMADO` |
| `max_fps` | Não definido (meta 30 FPS como referência, não trava) | `CONFIRMADO` (D-010) |

---

## 3. Física

| Item | Valor | Status |
|---|---|---|
| Motor 3D | Jolt Physics | `CONFIRMADO` |
| Camadas nomeadas | 1 `ambiente`, 2 `player`, 3 `inimigos`, 4 `interagiveis`, 9 `obj` | `CONFIRMADO` (nomes); uso operacional: `PROPOSTO` |
| Colisão player | `BoxShape3D 0.6 × 1.2 × 0.6` (CharacterBody3D) | `CONFIRMADO` |
| Máscara chão | `StaticBody3D.collision_mask = 2` (player layer) | `CONFIRMADO` (pré-existente) |

---

## 4. Estrutura de Diretórios

```text
res://
├── Assets/            # characters, environments, audio, ui, player (pré-existente)
├── Scenes/            # core, characters, levels, enemies, ui + cenas pré-existentes
├── Scripts/           # core, characters, systems, enemies, interactions, debug + player.gd
├── resources/
├── tests/             # validadores oficiais (fundação, protótipo, locomoção)
├── docs/
├── project.godot
├── AGENTS.md
├── icon.svg
├── .gitignore
└── .editorconfig
```

### Nota sobre caixa das pastas — `PROPOSTO`

Raízes `Assets/`, `Scenes/`, `Scripts/` já existiam com caixa maiúscula. Windows é *case-insensitive*; criar `assets/` conflitaria com Linux. Decisão: **manter caixa existente**; subpastas dentro dela. Normalizar para minúsculas = `PENDENTE` (exige atualizar caminhos em `.tscn`, `.import`, `project.godot`).

---

## 5. Cadeia de Cenas

```text
application/run/main_scene = res://Scenes/core/main.tscn   (bootstrap — TAREFA 001)
└── WorldTest  → res://Scenes/world_test.tscn             (cena de teste — preservada)
    ├── Sun, WorldEnvironment, StaticBody3D/chao
    └── Player → res://Scenes/Player.tscn                 (TAREFA 002: controlador + visual + câmera)
        ├── CharacterBody3D (Scripts/player.gd)
        │   ├── AnimatedSprite3D (Scripts/player_visual.gd — 8 direções)
        │   └── CollisionShape3D (BoxShape3D 0.6 × 1.2 × 0.6)
        └── Camera3D (Scripts/follow_camera.gd)           ← única ativa
ReferenceGeometry (bloco, pilastro, laje, marcador + 4 paredes visíveis — provisórios)
OverviewCamera (preservada, inativa — reserva para áreas especiais)
DebugOverlay (CanvasLayer — painel F3 de diagnóstico; só existe em build de depuração)
```

- `Player/Camera3D` (`follow_camera.gd`, `current = true`) é a **única câmera ativa** na execução normal; `OverviewCamera` permanece na árvore porém inativa (resolução explícita do conflito — D-006/D-015).
- Anomalia de transform do `Player/Camera3D` (TAREFA 001) corrigida: nó com transform identidade; `follow_camera.gd` redefine posição global e `look_at` a cada frame (D-015).
- Câmeras especiais em áreas específicas (reaproveitar `OverviewCamera`): `PENDENTE`.
- Arquitetura do personagem: **movimento** (`player.gd`) e **apresentação visual** (`player_visual.gd`) separados; visual lê velocidade do corpo pai e orientação relativa à câmera.
- Apresentação visual: **oito setores angulares de 45°** com **histerese de 5°** (`facing_hysteresis_degrees`) e espelhamento horizontal para três direções esquerdas (TAREFA 003.1).
- **Posição canônica do protagonista: `WorldTest/Player/CharacterBody3D`** (TAREFA 002.1). Raiz `Player` (`Node3D`) = agrupador de instância/ponto de spawn; fica parada no spawn e **não acompanha** o corpo após movimento (`move_and_slide` desloca só o `CharacterBody3D`). Sistemas futuros (spawn, save/load, minimapa, mira) devem ler/escrever posição do `CharacterBody3D` — ver D-016.

---

## 6. Input

Ações em `project.godot` (`CONFIRMADO` — validação automatizada e manual do criador):

| Ação | Teclas | Uso |
|---|---|---|
| `move_left` | A / Seta ← | Movimentação |
| `move_right` | D / Seta → | Movimentação |
| `move_up` | W / Seta ↑ | Movimentação |
| `move_down` | S / Seta ↓ | Movimentação |
| `interact` | E | Reservado (sem design definido) |
| `sprint` | Shift | Corrida |
| `crouch` | Ctrl | Agachamento |
| `dodge` | Espaço | Esquiva |
| Diagnóstico | F3 | Painel de debug (não é ação do `InputMap`) |

Ações built-in `ui_*` continuam disponíveis. Desde TAREFA 002, `Scripts/player.gd` usa `move_*` (WASD + setas).

### Semântica de Modificadores (corrigida na TAREFA 003.2)

Em `InputEventKey::action_match` (Godot 4.6), tecla pressionada só casa com ação se evento físico contiver todos os modificadores exigidos. No Windows, evento da própria tecla Shift/Ctrl chega **sem** seu modificador. Por isso, `sprint` e `crouch` vinculadas apenas à tecla física, sem exigir `shift_pressed`/`ctrl_pressed` no evento. Correção validada por eventos simulados com semântica real do Windows e teste manual do criador (Shift/Ctrl antes e depois das direcionais).

---

## 7. Ferramentas de Desenvolvimento

- `Scripts/debug/debug_overlay.gd` (`DebugOverlay` em `main.tscn`): painel F3 somente leitura, oculto por padrão, ativo apenas em `OS.is_debug_build()`, atualizado por `Timer` a cada 0,2 s, sem capturar mouse nem consumir input.
- Painel é ferramenta permanente de desenvolvimento e está versionado; **não** confundir com scripts temporários `tests/debug_test*.gd`.

---

## 8. Desempenho

- **Meta**: 30 FPS estáveis em hardware modesto (`CONFIRMADO`).
- **Hardware de referência**: Intel Core i5 11ª geração, 8 GB RAM, GPU Intel integrada (`CONFIRMADO` — `AGENTS.md` v2.0).
- `application/run/max_fps` **não definido**: meta de 30 FPS como referência mínima, sem travar (D-010, `CONFIRMADO` TAREFA 002.1).
- **Orçamento**: ~33,3 ms/frame. Evitar overdraw, limitar draw calls, texturas potência-de-dois, shaders leves, particle systems controlados.

---

## 9. Autoloads e Plugins

- Nenhum autoload customizado. Nenhuma dependência externa (`CONFIRMADO` — regra TAREFA 001).
- Plugins OpenCode globais detectados: `opencode-free-model-router`, `rtk` (não modificados pelo projeto).

---

## 10. Testes Automatizados

| Validador | Cobertura | Verificações |
|---|---|---:|
| `tests/validate_foundation.gd` | Cena principal, input, recursos, câmeras | 28 |
| `tests/validate_character_prototype.gd` | Estrutura personagem, colisões, câmera, taxa de quadros | 42 |
| `tests/validate_locomotion.gd` | Input físico, corrida/agachamento, esquiva, cooldown, 8 direções, painel F3 | 167 |
| **Total** | — | **237** |

Execução (exit 0 = aprovado):

```powershell
$godot = "C:\Users\felip\OneDrive\Área de Trabalho\Godot_v4.6.2-stable_win64.exe"
& $godot --headless --path . --editor --import --quit
& $godot --headless --path . -s res://tests/validate_foundation.gd
& $godot --headless --path . -s res://tests/validate_character_prototype.gd
& $godot --headless --path . -s res://tests/validate_locomotion.gd
& $godot --headless --path . --quit-after 90
```

---

## 11. Decisões Arquiteturais Confirmadas (resumo)

| ID | Decisão | Referência |
|---|---|---|
| D-001 | Godot 4.6.x (instalada 4.6.2) | `project.godot` |
| D-002 | Renderizador Forward+ | `project.godot` |
| D-003 | Física Jolt 3D | `project.godot` |
| D-004 | Caixa maiúscula raízes (`Assets/`, `Scenes/`, `Scripts/`) | `PROPOSTO` |
| D-005 | Cena bootstrap `Scenes/core/main.tscn` | `PROPOSTO` |
| D-006 | `Player/Camera3D` única ativa; `OverviewCamera` inativa reserva | `CONFIRMADO` |
| D-007 | Input `move_*` (WASD+setas); `ui_*` preservadas | `CONFIRMADO` |
| D-008 | Git init, `.gitignore`, primeiro commit `e14cfab` | `CONFIRMADO` |
| D-010 | Meta 30 FPS sem travar (`max_fps` não definido) | `CONFIRMADO` |
| D-012 | `AnimatedSprite3D` provisório, sem billboard, `pixel_size` | `CONFIRMADO` |
| D-015 | Anomalia câmera corrigida (transform identidade + `follow_camera.gd`) | `CONFIRMADO` |
| D-016 | `CharacterBody3D` = posição canônica; raiz `Player` = agrupador | `CONFIRMADO` |
| D-018 | 8 direções (setores 45° + histerese 5° + espelhamento 3 esquerdas) | `CONFIRMADO` |
| D-019 | Locomoção: corrida/agachamento/esquiva; prioridade DODGE > CROUCH > RUN > WALK > IDLE | `CONFIRMADO` |
| D-020 | `sprint`/`crouch` apenas tecla física (sem modificador no evento) | `CONFIRMADO` |
| D-021 | Painel F3 permanente, só debug, só leitura | `CONFIRMADO` |

---

## 12. Pendências Técnicas

| Item | Status | Observação |
|---|---|---|
| Driver Linux / Vulkan | `PENDENTE` | Validar em máquina Linux |
| Normalização pastas para minúsculas | `PENDENTE` | Exige refatoração de referências |
| Câmeras especiais / `OverviewCamera` | `PENDENTE` | Sistema futuro de câmera |
| Perfis gráficos (baixo/médio/alto) | `PENDENTE` | Definir com artista |
| Tratamento pixel art (mipmaps, anisotropia) | `PENDENTE` | Validar com protótipo |
| Sombras (tempo real vs. baked vs. projetadas) | `PENDENTE` | Performance GPU integrada |
| Pipeline importação artística (naming, pastas) | `PENDENTE` | TAREFA 008.1 |
| LODs meshes 3D distantes | `PENDENTE` | Otimização |
| Atlases de textura (packing auto vs. manual) | `PENDENTE` | Otimização |
| Sistema de navegação inimigos (dinâmico vs. manual) | `PENDENTE` | GDD §5 |
| Salvamento manual vs. checkpoint (persistência estado) | `PENDENTE` | GDD §9 |
| Transformação regional segura (terreno, física, inimigos) | `PENDENTE` | GDD §7 (crítico) |
| Vida/cura, progressão por mecânicas (sem XP) | `PENDENTE` | GDD §3, §8 |

---

## 13. Referências

- `docs/00_GAME_VISION.md` — visão geral
- `docs/01_GAME_DESIGN.md` — narrativa e mecânicas que fundamentam requisitos técnicos
- `docs/03_SYSTEMS.md` — catálogo de sistemas
- `docs/04_ROADMAP.md` — tarefas
- `docs/05_DECISIONS.md` — decisões com IDs
- `docs/06_PROGRESS.md` — histórico
- `docs/08_ART_DIRECTION.md` — direção visual e parâmetros pendentes
- `openspec/config.yaml` — contexto do projeto para OpenSpec
