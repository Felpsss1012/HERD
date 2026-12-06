# 07 — Handoff (AI HANDOFF)

> **Status:** `CONFIRMADO` / `PENDENTE` conforme indicado. Compacto para iniciar nova sessão sem reauditar.

## Estado técnico
- Engine: Godot 4.6.2 (projeto 4.6). Executável: `C:\Users\felip\OneDrive\Área de Trabalho\Godot_v4.6.2-stable_win64.exe` (fora do PATH).
- Render: Forward+ / Jolt / `d3d12` (Windows). Vulkan Linux `PENDENTE` validação.
- Cena principal: `res://Scenes/core/main.tscn` → `WorldTest` (`world_test.tscn`) → `Player` (`Player.tscn`) → `CharacterBody3D` + `AnimatedSprite3D` + `Camera3D`.
- Posição canônica: `WorldTest/Player/CharacterBody3D` (D-016). Raiz `Player` = agrupador/spawn.
- Câmera ativa: `Scripts/follow_camera.gd` (dist 7, pitch 35°, yaw 0). `OverviewCamera` inativa (reserva).
- Scripts-chave: `Scripts/player.gd`, `Scripts/player_visual.gd`, `Scripts/follow_camera.gd`, `Scripts/debug/debug_overlay.gd` (F3), `Scripts/debug/ramp_geometry.gd` (infraestrutura de teste).
- Locomoção `IMPLEMENTADO` e validada: WALK/RUN/CROUCH/DODGE, 8 orientações, cooldown 1,5 s, sem salto. LOC-001 implementada e validada manualmente; LOC-002 pendente.
- Regressão de referência: 333/333 verificações nos quatro validadores + 5 testes GUT (115 asserções).
- Arena de testes: `Scenes/debug/locomotion_test_arena.tscn` (F6); diagnóstico pelo painel F3. Rampas são infraestrutura de teste, não padrão definitivo de mapas.

## Ferramentas e política (obrigatória)
- OpenCode v2.4.5; OpenSpec v2.3.0 (`spec-driven`); RTK 1.3.0 integrado (hook comprovado; ganho histórico 17,3%, não garantia total).
- Router do projeto: `.opencode/free-model-router.json` = `{"mode":"off"}` (D-029). Limitação: não bloqueia seleção manual de modelo pago nem caminhos fora do plugin.
- **Política fail-closed:** usar apenas modelos gratuitos aprovados; ao limite/indisponibilidade, trocar manualmente para outro aprovado ou interromper. **Sem fallback pago sem autorização.**
- Modelos aprovados (provisórios): `opencode/deepseek-v4.1-flash-free`, `opencode/iceman-free`. Outros/`stored`/Ollama: só com verificação de gratuidade/adequação.

## Git / base
- `main` em `154882f` (`docs: consolidate HERD game design and visual production planning`), alinhado a `origin/main`.
- Working tree (TAREFA 007.3, sem commit/push): implementação da LOC-001, GUT 9.6.1 (`addons/gut/`), arena/rampas, validadores e testes GUT, docs atualizados, `openspec/specs/player-dodge/spec.md` e change arquivada em `openspec/changes/archive/2026-12-06-restrict-dodge-to-ground/`.
- Não versionar: `test_output.txt`, `tests/debug_test*.gd*`, `sprites.md` (ver `.gitignore`).

## Estado de implementação
- Implementado: fundação, protótipo 2.5D, locomoção/8 direções/cooldown/F3, LOC-001 (esquiva somente no chão, incluindo Caso H), arena de testes/rampas, testes GUT, OpenSpec, RTK+router config projeto, consolidação GDD v1.1 (docs).
- Não implementado: LOC-002, interação, furtividade, transformação regional, combate ambiental, salvamento/checkpoints, diálogos/moralidade, inventário/progressão, capítulos jogáveis.

## Restrições fundamentais
- Arte final humana; IA só referência/programação. Sem salto. Sem arte final por IA.
- Não inventar decisões de design. Não commitar/push sem autorização.
- Tarefa 007.3 é documental/OpenSpec: não alterar gameplay, cenas, assets ou testes.

## Pendências imediatas
1. Validar e commitar/pushar a consolidação da LOC-001, da arena e da change OpenSpec (autorização pendente).
2. **Próxima etapa:** **LOC-002** — redução física da altura do colisor durante o agachamento, via OpenSpec.
3. TAREFA 008: validação gráfica/desempenho + exportação/validação Windows/Linux.
4. TAREFA 008.1: padronização artística e atualização dos sprites do protagonista.

## Limitação da fonte (registrar)
- Consolidação usou `docs/01_GAME_DESIGN.md` do commit `c8c63f9` como fonte histórica disponível no repositório. O pacote externo integral não foi consultado diretamente; não declarar equivalência absoluta com documentos externos não comparados.

## Referências (consultar sob demanda)
- Visão/GDD: `docs/00_GAME_VISION.md`, `docs/01_GAME_DESIGN.md`
- Técnica/sistemas: `docs/02_TECHNICAL_ARCHITECTURE.md`, `docs/03_SYSTEMS.md`
- Planejamento/decisões/progresso: `docs/04_ROADMAP.md`, `docs/05_DECISIONS.md`, `docs/06_PROGRESS.md`
- Arte: `docs/08_ART_DIRECTION.md`, `docs/09_SPRITE_CHECKLIST.md`, `docs/10_TILESET_CHECKLIST.md`, `docs/11_COLOR_PALETTES.md`
- Processo: `AGENTS.md`, `openspec/`