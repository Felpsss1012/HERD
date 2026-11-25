# 02 — Arquitetura Técnica

> **Legenda de status:** `CONFIRMADO` · `PROPOSTO` · `PENDENTE`.

## 1. Engine e versão

| Item | Valor | Status |
|---|---|---|
| Versão exigida pelo projeto | 4.6 (`config/features=PackedStringArray("4.6", "Forward Plus")`) | `CONFIRMADO` (`project.godot`) |
| Versão instalada no ambiente | Godot 4.6.2.stable.official (win64) | `CONFIRMADO` (auditoria TAREFA 001) |

Compatível: a 4.6.2 é patch da mesma minor exigida.

## 2. Renderização e gráficos

| Item | Valor | Status |
|---|---|---|
| Renderizador | Forward+ | `CONFIRMADO` |
| Driver de renderização (Windows) | `d3d12` | `CONFIRMADO` |
| Filtro de textura padrão | Nearest (`default_texture_filter=0`) — adequado a pixel art | `CONFIRMADO` |
| Filtro anisotrópico | 0 (desativado) | `CONFIRMADO` |
| Janela | Sem borda; stretch `canvas_items` com escala inteira | `CONFIRMADO` |
| Driver no Linux | Padrão da Godot (Vulkan) | `PENDENTE` — validar em máquina Linux |

## 3. Física

| Item | Valor | Status |
|---|---|---|
| Motor 3D | Jolt Physics | `CONFIRMADO` |
| Camadas nomeadas | 1 `ambiente`, 2 `player`, 3 `inimigos`, 4 `interagiveis`, 9 `obj` | `CONFIRMADO` (nomes existentes); uso operacional: `PROPOSTO` |

## 4. Estrutura de diretórios

```text
res://
├── Assets/            # characters, environments, audio, ui, player (pré-existente)
├── Scenes/            # core, characters, levels, enemies, ui + cenas pré-existentes
├── Scripts/           # core, characters, systems, enemies, interactions + player.gd
├── resources/
├── tests/
├── docs/
├── project.godot
├── AGENTS.md
└── icon.svg
```

### Nota sobre caixa das pastas — `PROPOSTO`

As raízes `Assets/`, `Scenes/` e `Scripts/` já existiam com caixa maiúscula. Como o Windows é *case-insensitive*, criar `assets/` produziria o mesmo diretório de `Assets/` e geraria conflito de referências no Linux (alvo do projeto). Decisão técnica adotada: **manter a caixa existente** e criar as subpastas dentro dela. Normalizar tudo para minúsculas é `PENDENTE` (exigiria atualizar caminhos em `.tscn`, `.import` e `project.godot`, com verificação de referências).

## 5. Cadeia de cenas

```text
application/run/main_scene = res://Scenes/core/main.tscn   (bootstrap — criado na TAREFA 001)
└── WorldTest  → res://Scenes/world_test.tscn             (cena de teste — preservada)
    ├── Sun, WorldEnvironment, StaticBody3D/chao
    └── Player → res://Scenes/Player.tscn                 (TAREFA 002: controlador + visual + câmera)
        ├── CharacterBody3D (Scripts/player.gd)
        │   ├── AnimatedSprite3D (Scripts/player_visual.gd)
        │   └── CollisionShape3D (BoxShape3D 0.6 × 1.2 × 0.6)
        └── Camera3D (Scripts/follow_camera.gd)           ← única ativa
ReferenceGeometry (bloco, pilastro, laje, marcador + 4 paredes visíveis — provisórios)
OverviewCamera (preservada, inativa — reserva para áreas especiais)
```

- `Player/Camera3D` (`follow_camera.gd`, `current = true`) é a **única câmera ativa** na execução normal; `OverviewCamera` permanece na árvore porém inativa (resolução explícita do conflito — D-006/D-015).
- A anomalia de transform do `Player/Camera3D` (TAREFA 001) foi corrigida: o nó está com transform identidade e `follow_camera.gd` redefine posição global e orientação (`look_at`) a cada frame, anulando transformações herdadas (D-015).
- Câmeras especiais em áreas específicas (reaproveitar `OverviewCamera`): `PENDENTE` — futuro sistema de câmera.
- Arquitetura do personagem: **movimento** (`player.gd`) e **apresentação visual** (`player_visual.gd`) são scripts separados; o visual apenas lê a velocidade do corpo pai e a orientação relativa à câmera.
- **Posição canônica do protagonista: `WorldTest/Player/CharacterBody3D`** (TAREFA 002.1). A raiz `Player` (`Node3D`) é apenas um agrupador de instância: fica parada no ponto de spawn e **não acompanha** o corpo após o movimento (`move_and_slide` desloca só o `CharacterBody3D`). Sistemas futuros (spawn, save/load, minimapa, mira) devem ler/escrever a posição do `CharacterBody3D` — ver D-016.

## 6. Input

Ações mínimas adicionadas em `project.godot` (`PROPOSTO`, aguardando validação em jogo):

| Ação | Teclas |
|---|---|
| `move_left` | A / Setas ← |
| `move_right` | D / Setas → |
| `move_up` | W / Setas ↑ |
| `move_down` | S / Setas ↓ |
| `interact` | E |

As ações built-in `ui_*` continuam disponíveis. Desde a TAREFA 002, `Scripts/player.gd` usa as ações `move_*` (WASD + setas), conforme exigência da tarefa.

## 7. Desempenho

- Meta: 30 FPS estáveis em hardware modesto (`CONFIRMADO`).
- `application/run/max_fps` **não é definido**: a meta de 30 FPS vale como referência mínima de desempenho, sem travar o jogo em 30 FPS (D-010, `CONFIRMADO` na TAREFA 002.1).

## 8. Autoloads e plugins

Nenhum. Nenhuma dependência externa (`CONFIRMADO` — regra da TAREFA 001).
