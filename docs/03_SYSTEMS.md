# 03 — Sistemas (SYSTEMS)

> **Legenda de status:** `CONFIRMADO` · `PROPOSTO` · `PENDENTE`.
> Regra das TAREFA 001/002: **nenhum sistema de gameplay avançado foi implementado** (sem combate, inventário, NPCs, inimigos, salto ou transformação de realidade).

## 1. Sistemas existentes no projeto

| Sistema | Arquivo | Origem | Status |
|---|---|---|---|
| Controlador do protagonista (CharacterBody3D, 8 direções, `move_*`, sem salto) | `Scripts/player.gd` | TAREFA 002 (substituiu o movimento básico com `ui_*`) | `CONFIRMADO` |
| Apresentação visual (escolha de sprite em 4 direções relativas à câmera) | `Scripts/player_visual.gd` | TAREFA 002 | `CONFIRMADO` |
| Câmera inclinada com acompanhamento suave (única ativa) | `Scripts/follow_camera.gd` | TAREFA 002 | `CONFIRMADO` |
| Sprite 2D direcional em 3D (AnimatedSprite3D, 4 direções × 4 frames) | `Scenes/Player.tscn` | Pré-existente; estendido na TAREFA 002 (scripts + câmera) | `CONFIRMADO` — preservado |
| Cena de teste 3D (chão, sol, ambiente, player) | `Scenes/world_test.tscn` | Pré-existente | `CONFIRMADO` — preservada |
| Cadeia de inicialização + geometria de referência + paredes visíveis | `Scenes/core/main.tscn` | TAREFA 001; ampliado na TAREFA 002 | `CONFIRMADO` |
| Mapa de input mínimo (`move_*`, `interact`) | `project.godot` | TAREFA 001 | `CONFIRMADO` |
| Validação automatizada da fundação e do protótipo de personagem | `tests/validate_foundation.gd`, `tests/validate_character_prototype.gd` | TAREFA 001 / TAREFA 002 | `CONFIRMADO` |

## 2. Sistemas previstos (não implementados)

Os itens abaixo decorrem dos pilares do jogo. Nenhum deles foi implementado; todos aguardam o GDD v1.1 e planejamento próprio.

| Sistema | Pilares relacionados | Status |
|---|---|---|
| Exploração (navegação, descoberta de áreas) | Exploração | `PENDENTE` — GDD |
| Furtividade (detecção, visão, som) | Furtividade | `PENDENTE` — GDD |
| Combate ambiental | Combate ambiental | `PENDENTE` — GDD |
| Transformação regional da realidade | Transformação regional | `PENDENTE` — GDD |
| Handoff dinâmico de câmera entre áreas especiais (reaproveitar `OverviewCamera`) | Infra | `PENDENTE` — TAREFA 002 estabeleceu câmera única ativa; câmeras especiais ficam para tarefa futura |
| Interação com objetos (ação `interact`) | Exploração | `PROPOSTO` — sem design definido |
| Inventário, salvamento, IA de inimigos | Diversos | `PENDENTE` — fora do escopo desta tarefa |

## 3. Regras de evolução

- Implementar apenas sistemas aprovados pelo criador (ver `04_ROADMAP.md` e `05_DECISIONS.md`).
- Seguir o fluxo de `AGENTS.md`: análise → implementação → validação.
