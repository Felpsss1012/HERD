# 07 — Handoff para o próximo agente (AI HANDOFF)

## Estado atual do projeto

- Engine: Godot **4.6.2** (projeto exige 4.6). Executável: `C:\Users\felip\OneDrive\Área de Trabalho\Godot_v4.6.2-stable_win64.exe` (não está no PATH).
- Renderizador Forward+, física Jolt, driver `d3d12` no Windows.
- TAREFA 002 concluída (implementação + validação headless) e TAREFA 002.1 consolidada (**validação visual pendente** — ver `06_PROGRESS.md`).
- **Posição canônica do protagonista = `WorldTest/Player/CharacterBody3D`** (D-016): a raiz `Player` (`Node3D`) é só agrupador/spawn e fica parada após o movimento. Não ler posição do jogador na raiz.
- Cena principal: `res://Scenes/core/main.tscn` → instancia `res://Scenes/world_test.tscn` → instancia `res://Scenes/Player.tscn`.
- Personagem: `CharacterBody3D` + `Scripts/player.gd` (8 direções, `move_*`, sem salto) e `Scripts/player_visual.gd` (sprite em 4 direções relativas à câmera).
- Câmera ativa: `WorldTest/Player/Camera3D` (`Scripts/follow_camera.gd`, inclinada e suavizada) — **única ativa**. `OverviewCamera` permanece preservada e inativa (reserva para áreas especiais, D-006).
- Input: ações `move_left/right/up/down` (WASD + setas) e `interact` (E); `Scripts/player.gd` usa `move_*` desde a TAREFA 002.
- Git: repositório local inicializado, **índice preparado (51 arquivos staged) e nenhum commit** — aguarda aprovação visual + autorização explícita (D-008). `.gitignore` presente (`.godot/`, binários, temporários, `*.log`).
- Documentação: `docs/00..07` (02, 03, 05, 06 e 07 atualizados na TAREFA 002). **GDD v1.1 ausente** → decisões de design `PENDENTE` (D-009).

## Como validar (sempre executar após mudanças)

```powershell
$godot = (Get-ChildItem "$env:USERPROFILE\OneDrive" -Filter "Godot*.exe" -Depth 1 | Select-Object -First 1).FullName
& $godot --headless --path . --editor --import --quit      # importação
& $godot --headless --path . -s res://tests/validate_foundation.gd          # teste da fundação (exit 0 = OK)
& $godot --headless --path . -s res://tests/validate_character_prototype.gd # teste do protótipo (exit 0 = OK)
& $godot --headless --path . --quit-after 90               # execução da cena principal
```

O `validate_foundation.gd` cobre: cena principal configurada, ações de input, carregamento de recursos-chave, nós obrigatórios e conflito de câmeras (OverviewCamera inativa / câmera do Player ativa). O `validate_character_prototype.gd` cobre: estrutura do personagem (controlador, colisão, sprite, câmera), colisões, diagonal normalizada, 4 orientações do sprite, enquadramento da câmera e independência de taxa de quadros.

## Convenções

- Responder em português brasileiro; seguir `AGENTS.md` (fluxo análise → implementação → validação).
- Status de documentos: `CONFIRMADO` / `PROPOSTO` / `PENDENTE`. Não inventar decisões de game design.
- Pastas raízes com caixa maiúscula (`Assets/`, `Scenes/`, `Scripts/`) — não criar duplicatas minúsculas no Windows (D-004).
- Manter tipagem estática, `@export`/`@onready`, sinais para desacoplamento (`AGENTS.md` §4).
- Não commitar sem autorização; não executar operações destrutivas.

## Cuidados conhecidos

1. **Validação visual pendente**: o headless não mostra imagem. Conferir na janela do jogo: enquadramento da câmera, legibilidade do sprite nas 4 direções, paredes/obstáculos visíveis. (A sonda temporária `tests/_visual_probe_temp.gd` foi removida na TAREFA 002.1 — D-017; o teste manual é feito com WASD na janela do jogo.)
2. **Anomalia da câmera corrigida** na TAREFA 002 (D-015): `Player/Camera3D` está com transform identidade e `follow_camera.gd` redefine posição/orientação globais por frame. Se a árvore de cenas mudar, o teste de base ortogonal do protótipo detecta regressão.
3. **OneDrive**: o projeto vive em OneDrive; o cache `.godot/` pode gerar conflitos de sincronização.
4. `world_test.tscn` tem `StaticBody3D.collision_mask = 2` e o player em `collision_layer = 2` — funcionam, mas é um arranjo pré-existente a revisar quando houver mais atores de física.
5. Sem execução em Linux até agora.
6. `move_speed`/`acceleration`/`deceleration`/`gravity` e `distance`/`pitch_degrees`/`follow_sharpness` são valores provisórios exportados — calibrar após validação visual.

## Próxima tarefa recomendada

1. **Validação visual na janela do jogo** (`& $godot --path .`) — pendência humana que bloqueia o commit.
2. Com aprovação visual, solicitar autorização explícita e executar o primeiro commit:
   ```powershell
   git commit -m "TAREFA 001-002.1: fundação, protótipo de personagem 2.5D e consolidação"
   ```
3. Importação do GDD v1.1 (desbloqueia `01_GAME_DESIGN.md`). Ver `04_ROADMAP.md`.
