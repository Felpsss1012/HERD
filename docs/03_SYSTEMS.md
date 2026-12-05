# 03 — Sistemas (SYSTEMS)

> **Legenda de status:** `CONFIRMADO` · `PROPOSTO` · `PENDENTE`.
> Estado após a TAREFA 003.2: a **locomoção do protagonista** está implementada e validada. Sistemas avançados de gameplay (combate, furtividade, inventário, NPCs, inimigos, transformação de realidade) continuam **não implementados**.

## 1. Sistemas existentes no projeto

| Sistema | Arquivo | Origem | Status |
|---|---|---|---|
| Controlador do protagonista (CharacterBody3D, 8 direções, estados IDLE/WALK/RUN/CROUCH/DODGE, sem salto) | `Scripts/player.gd` | TAREFA 002; corrida/agachamento/esquiva na TAREFA 003 | `CONFIRMADO` |
| Apresentação visual em **oito direções** relativas à câmera, com espelhamento e histerese de 5° | `Scripts/player_visual.gd` | TAREFA 002 (4 direções) → TAREFA 003.1 (8 direções) | `CONFIRMADO` |
| Câmera inclinada com acompanhamento suave (única ativa) | `Scripts/follow_camera.gd` | TAREFA 002 | `CONFIRMADO` |
| Sprite 2D direcional em 3D (AnimatedSprite3D; 5 spritesheets, 4 frames) | `Scenes/Player.tscn` | Pré-existente; estendido na TAREFA 002 | `CONFIRMADO` — preservado |
| Cena de teste 3D (chão, sol, ambiente, player) | `Scenes/world_test.tscn` | Pré-existente | `CONFIRMADO` — preservada |
| Cadeia de inicialização + geometria de referência + paredes visíveis | `Scenes/core/main.tscn` | TAREFA 001; ampliado na TAREFA 002 | `CONFIRMADO` |
| Mapa de input (`move_*`, `interact`, `sprint`, `crouch`, `dodge`) | `project.godot` | TAREFA 001; ampliado na TAREFA 003 | `CONFIRMADO` |
| Painel de diagnóstico F3 (somente debug, somente leitura) | `Scripts/debug/debug_overlay.gd` | TAREFA 003.2 | `CONFIRMADO` |
| Validação automatizada da fundação, do protótipo e da locomoção | `tests/validate_foundation.gd`, `tests/validate_character_prototype.gd`, `tests/validate_locomotion.gd` | TAREFAS 001/002/003 | `CONFIRMADO` |

## 1.1. Locomoção e esquiva — parâmetros atuais

Valores do protótipo, sujeitos a balanceamento (`@export` em `Scripts/player.gd` / `Scenes/Player.tscn`):

| Parâmetro | Valor |
|---|---:|
| Caminhada (`move_speed`) | 4,0 u/s |
| Corrida (`move_speed × run_speed_multiplier`) | 6,8 u/s |
| Agachamento (`move_speed × crouch_speed_multiplier`) | 2,0 u/s |
| Distância nominal da esquiva | 3,0 unidades |
| Duração ativa da esquiva | 0,35 s |
| Recuperação | 0,20 s |
| Cooldown após a fase ativa (inclui a recuperação) | 1,5 s |
| Intervalo total entre esquivas | ≈ 1,85 s |

- Prioridade de estado: esquiva > agachamento > corrida > caminhada > idle.
- Movimento relativo ao plano horizontal da câmera; diagonais normalizadas por `Input.get_vector`.
- Sem salto; gravidade aplicada apenas para manter o corpo no chão.
- Esquiva sem invulnerabilidade (LOC-003 preservado) e sem estado `RECOVERY` separado.
- Tentativas de esquiva durante ativo/recuperação/cooldown são ignoradas, não reiniciam o timer e não entram em fila; segurar Espaço não dispara novas esquivas.
- LOC-001 (esquiva somente no chão) e redução física de altura no agachamento (LOC-002) permanecem **pendentes**.

## 2. Sistemas previstos (não implementados)

Os itens abaixo decorrem dos pilares do jogo. Nenhum deles foi implementado; aguardam a consolidação do Game Design e planejamento próprio.

| Sistema | Pilares relacionados | Status |
|---|---|---|
| Exploração (navegação, descoberta de áreas) | Exploração | `PENDENTE` — GDD |
| Furtividade (detecção, visão, som) | Furtividade | `PENDENTE` — GDD |
| Combate ambiental | Combate ambiental | `PENDENTE` — GDD |
| Transformação regional da realidade | Transformação regional | `PENDENTE` — GDD |
| Handoff dinâmico de câmera entre áreas especiais (reaproveitar `OverviewCamera`) | Infra | `PENDENTE` — câmera única ativa; câmeras especiais ficam para tarefa futura |
| Interação com objetos (ação `interact`) | Exploração | `PROPOSTO` — sem design definido |
| Inventário, salvamento, IA de inimigos | Diversos | `PENDENTE` — fora do escopo |

### 2.1. Pendências específicas de locomoção

| Item | Status |
|---|---|
| LOC-001 — esquiva somente no chão | `PENDENTE` — aprovado, implementação pendente |
| LOC-002 — agachamento reduz altura física (colisor) | `PENDENTE` — redução de velocidade já implementada |
| Refinar estado `DODGE` durante a recuperação (avaliar estado separado) | `PENDENTE` |
| Avaliar a distância efetiva da esquiva | `PENDENTE` |

## 3. Regras de evolução

- Implementar apenas sistemas aprovados pelo criador (ver `04_ROADMAP.md` e `05_DECISIONS.md`).
- Seguir o fluxo de `AGENTS.md`: análise → implementação → validação.
