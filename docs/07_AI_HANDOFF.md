# 07 — Handoff para o próximo agente (AI HANDOFF)

> **Legenda de status:** `CONFIRMADO` · `PROPOSTO` · `PENDENTE`.
> Documento compacto para iniciar uma nova sessão sem repetir diagnósticos anteriores.

## 1. Estado atual

- Engine: **Godot 4.6.2** (projeto exige 4.6). Executável: `C:\Users\felip\OneDrive\Área de Trabalho\Godot_v4.6.2-stable_win64.exe` (fora do PATH).
- Renderizador Forward+, física Jolt, driver `d3d12` no Windows. Nenhuma alteração de renderizador nas TAREFAS 003–004.
- **Locomoção concluída e validada**: caminhada, corrida, agachamento, esquiva, máquina de estados, oito orientações visuais e cooldown.
- **Sem salto**. Sem combate, furtividade, inventário, NPCs, inimigos ou transformação de realidade.
- **OpenSpec inicializado** em 05/12/2026 (v2.3.0, schema `spec-driven`, skills em `.agents/skills/`); obrigatório para alterações complexas.
- **TAREFA 004** commitada e publicada: `1d13af8` (local e `origin/main`).
- **TAREFA 005 (05/12/2026)** — OpenSpec inicializado e configurado; arquivos ainda **não commitados**.

## 2. Arquitetura essencial

- Cena principal: `res://Scenes/core/main.tscn`
  → `WorldTest` (`Scenes/world_test.tscn`) → `Player` (`Scenes/Player.tscn`) → `CharacterBody3D` + `AnimatedSprite3D` + `Camera3D`.
- **Posição canônica do protagonista: `WorldTest/Player/CharacterBody3D`** (D-016). A raiz `Player` (`Node3D`) é apenas agrupador/spawn e não acompanha o corpo.
- Câmera ativa única: `WorldTest/Player/Camera3D` (`Scripts/follow_camera.gd`, distância 7, pitch 35°, yaw 0, suavização 12). `OverviewCamera` permanece inativa.
- Scripts: `Scripts/player.gd` (movimento/estado), `Scripts/player_visual.gd` (8 direções), `Scripts/follow_camera.gd`, `Scripts/debug/debug_overlay.gd` (painel F3).

## 3. Controles e valores atuais

| Entrada | Ação |
|---|---|
| WASD / setas | Movimentação relativa à câmera (8 direções) |
| Shift | Corrida |
| Ctrl | Agachamento |
| Espaço | Esquiva |
| F3 | Painel de diagnóstico (não é ação do `InputMap`) |
| E | `interact` reservada, sem design |

| Parâmetro | Valor |
|---|---:|
| Caminhada | 4,0 u/s |
| Corrida | 6,8 u/s |
| Agachamento | 2,0 u/s |
| Esquiva — distância nominal | 3,0 unidades |
| Esquiva — fase ativa | 0,35 s |
| Esquiva — recuperação | 0,20 s |
| Esquiva — cooldown (inclui recuperação) | 1,5 s |
| Intervalo total entre esquivas | ≈ 1,85 s |

- Prioridade de estado: esquiva > agachamento > corrida > caminhada > idle.
- Esquiva sem invulnerabilidade (LOC-003); estado `DODGE` permanece durante a recuperação (sem `RECOVERY` separado).
- Tentativas durante ativo/recuperação/cooldown são ignoradas; segurar Espaço não repete a esquiva.
- `sprint`/`crouch` são vinculadas apenas à tecla física (sem exigir o próprio modificador no evento) — correção da TAREFA 003.2, necessária no Windows.

## 4. Validação

```powershell
$godot = "C:\Users\felip\OneDrive\Área de Trabalho\Godot_v4.6.2-stable_win64.exe"
& $godot --headless --path . --editor --import --quit
& $godot --headless --path . -s res://tests/validate_foundation.gd
& $godot --headless --path . -s res://tests/validate_character_prototype.gd
& $godot --headless --path . -s res://tests/validate_locomotion.gd
& $godot --headless --path . --quit-after 90
```

- Fundação: **28 OK**, exit 0.
- Protótipo: **42 OK**, exit 0.
- Locomoção: **167 OK**, exit 0.
- **Total: 237 verificações**, sem falhas.
- Importação, parse dos scripts e carregamento da cena principal: exit 0.
- Validação manual do criador aprovada (locomoção, input antes/depois das direcionais, prioridade, cooldown, F3, oito orientações). **Velocidade exata da corrida não foi medida manualmente** — apenas por teste automatizado.

## 5. Estado do Git

- Branch `main`; HEAD `1d13af8`; `origin/main` em `1d13af8` (sincronizado).
- Remoto: `https://github.com/Felpsss1012/HERD.git`.
- **Novos arquivos não commitados** (TAREFA 005): `openspec/` (`config.yaml`, `specs/.gitkeep`, `changes/archive/.gitkeep`) e `.agents/skills/` (7 skills + `.openspec-target`).
- **Não versionar** (regras no `.gitignore`): `test_output.txt`, `tests/debug_test*.gd`, `tests/debug_test*.gd.uid`, `sprites.md` — preservados no disco.

## 6. Pendências

1. Autorizar e executar o commit dos arquivos do OpenSpec (TAREFA 005).
2. LOC-001 — esquiva somente no chão (via OpenSpec).
3. LOC-002 — redução física de altura do colisor ao agachar (via OpenSpec).
4. Refinar o estado `DODGE` durante a recuperação (avaliar `RECOVERY`).
5. Avaliar a distância efetiva da esquiva (desaceleração prolonga o deslocamento total).
6. Consolidar integralmente o Game Design v1.1 (tarefa específica; `01_GAME_DESIGN.md` contém o pacote de contextualização).
7. Validar desempenho gráfico (meta 30 FPS), exportação Windows/Linux e execução em Linux.
8. Verificar integração RTK e política de modelos gratuitos.

## 7. Convenções e cuidados

- Responder em português brasileiro; seguir `AGENTS.md` (análise → implementação → validação).
- Alterações complexas passam pelo OpenSpec: `openspec-propose` → revisão humana → `openspec-apply-change` → validação → `openspec-archive-change`.
- `AGENTS.md` atual é genérico e **compatível** com o projeto; não reescrever sem necessidade/autorização.
- Status: `CONFIRMADO` / `PROPOSTO` / `PENDENTE`. Não inventar decisões de game design.
- Pastas raízes com maiúscula (`Assets/`, `Scenes/`, `Scripts/`) — não criar duplicatas minúsculas (D-004).
- Não commitar/push sem autorização; não executar operações destrutivas.
- O painel F3 é ferramenta permanente de desenvolvimento (build de depuração), não um script temporário.
- OneDrive: cache `.godot/` pode gerar conflitos de sincronização.
- `world_test.tscn` usa `StaticBody3D.collision_mask = 2` e player em `collision_layer = 2` — arranjo pré-existente.

## 8. Próxima ação recomendada

Após autorização do criador: revisar e commitar os arquivos do OpenSpec (TAREFA 005). Em seguida, iniciar LOC-001 como proposta OpenSpec (proposta → aprovação → implementação → validação → arquivamento).
