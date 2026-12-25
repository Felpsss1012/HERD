# 07 — Handoff (AI HANDOFF)

> **Status:** `CONFIRMADO` / `PENDENTE` conforme indicado. Compacto para iniciar nova sessão sem reauditar.

## Estado técnico
- Engine: **Godot 4.8 Stable** (projeto `config/features="4.8"`; migrado de 4.6.2 em 18/12/2026). Executável 4.8 usado: `C:\Users\felip\AppData\Local\Temp\opencode\godot48\Godot_v4.8-stable_win64_console.exe` (fora do PATH); 4.6.2 preservada em `OneDrive\Área de Trabalho\Godot_v4.6.2-stable_win64.exe`. `Scripts/player.gd` usa API 4.8+ (`PhysicsIntersectShapeResult3D`), portanto não roda mais na 4.6.2.
- Render: Forward+ / Jolt / `d3d12` (Windows). Vulkan Linux `PENDENTE` validação.
- Cena principal: `res://Scenes/core/main.tscn` → `WorldTest` (`world_test.tscn`) → `Player` (`Player.tscn`) → `CharacterBody3D` + `AnimatedSprite3D` + `Camera3D`.
- Posição canônica: `WorldTest/Player/CharacterBody3D` (D-016). Raiz `Player` = agrupador/spawn.
- Câmera ativa: `Scripts/follow_camera.gd` (dist 7, pitch 35°, yaw 0). `OverviewCamera` inativa (reserva).
- Scripts-chave: `Scripts/player.gd`, `Scripts/player_visual.gd`, `Scripts/follow_camera.gd`, `Scripts/debug/debug_overlay.gd` (F3), `Scripts/debug/ramp_geometry.gd` (infraestrutura de teste).
- Locomoção `IMPLEMENTADO`: WALK/RUN/CROUCH/DODGE, 8 orientações, cooldown 1,5 s, sem salto. LOC-001 implementada e validada manualmente. LOC-002 (postura física do agachamento) implementada, validada por testes automatizados e com **validação manual aprovada pelo usuário**.
- LOC-002 (resumo): colisor 1,2 m (pé) / 0,9 m (agachado, A); transição instantânea (B); stay/auto sob obstáculo (C/D); esquiva agachada permitida e mantém postura (E/F); queda mantém postura (G); estado lógico separado da postura física (H). API: `is_physically_crouched()`, `is_forced_crouched()`, `get_collider_height()`. F3 exibe altura/postura/forçado.
- Regressão automatizada de referência em Godot 4.8 (18/12/2026): **333/333** verificações nos 4 validadores + **14 testes GUT / 200 asserções** (LOC-002: 9/85; arena: 5/115). `gdformat`/`gdlint` indisponíveis no ambiente (limitação).
- Migração 4.8: `project.godot` (`config/features="4.8"`) e `Scripts/player.gd` (`_has_stand_clearance` com `PhysicsDirectSpaceState3D.intersect_shape_into()` + `PhysicsIntersectShapeResult3D` reutilizado; non-allocating, D-035). Nenhuma cena/script removido ou recriado. Normalizações automáticas de cenas/imports/GUT feitas pelo editor 4.8 foram revertidas (diff mínimo; GUT 9.6.1 intacto). Sem commit/push.
- Plugins na 4.8: **GUT 9.6.1** passa via CLI, mas declara suporte oficial só até 4.6.x e emite aviso recomendando 9.7.1; no editor alerta popup de atualização (em headless gera `Window 0 spawned at invalid position` em `gut_plugin.gd:39`). Atualização do GUT não feita — aguarda autorização (D-036). **Godot Editor MCP `2026.12.11`** carrega/passa check-only sem erros observados; bridge WebSocket com servidor MCP ativo não exercitada.
- Arena de testes: `Scenes/debug/locomotion_test_arena.tscn` (F6); diagnóstico pelo painel F3. Inclui `CrouchGate` (vão livre 1,0 m, posição local arena `(-8, 0, 5)`, infraestrutura de teste) para validar passagem agachada. Rampas/CrouchGate são infraestrutura de teste, não padrão definitivo de mapas.

## Ferramentas e política (obrigatória)
- OpenCode v2.4.5; OpenSpec v2.3.0 (`spec-driven`); RTK 1.3.0 integrado (hook comprovado; ganho histórico 17,3%, não garantia total).
- Router do projeto: `.opencode/free-model-router.json` = `{"mode":"off"}` (D-029). Limitação: não bloqueia seleção manual de modelo pago nem caminhos fora do plugin.
- **Política fail-closed:** usar apenas modelos gratuitos aprovados; ao limite/indisponibilidade, trocar manualmente para outro aprovado ou interromper. **Sem fallback pago sem autorização.**
- Modelos aprovados (provisórios): `opencode/deepseek-v4.1-flash-free`, `opencode/iceman-free`. Outros/`stored`/Ollama: só com verificação de gratuidade/adequação.

## Git / base
- `main` em `fc7a500` (`feat(player): add physical crouch mechanics`), alinhado a `origin/main` no último commit local conhecido.
- Working tree: `M project.godot` (features 4.8 + `res://addons/godot_mcp/plugin.cfg` em plugins habilitados), `M Scripts/player.gd` (D-035), `M docs/02,05,06,07` e `openspec/config.yaml`; não rastreados preservados: `.opencode/skills/`, `addons/godot_mcp/`, `opencode.json`. Sem commit/push.
- Não versionar: `test_output.txt`, `tests/debug_test*.gd*`, `sprites.md` (ver `.gitignore`).

## Estado de implementação
- Implementado: fundação, protótipo 2.5D, locomoção/8 direções/cooldown/F3, LOC-001 (esquiva somente no chão, incluindo Caso H), LOC-002 (agachamento físico, A–H; validação manual aprovada), arena de testes/rampas/CrouchGate, testes GUT, OpenSpec, RTK+router config projeto, consolidação GDD v1.1 (docs).
- Não implementado: interação, furtividade, transformação regional, combate ambiental, salvamento/checkpoints, diálogos/moralidade, inventário/progressão, capítulos jogáveis.

## Restrições fundamentais
- Arte final humana; IA só referência/programação. Sem salto. Sem arte final por IA.
- Não inventar decisões de design. Não commitar/push sem autorização.
- Não arquivar a change LOC-002 nem executar commit/push nesta etapa.

## Pendências imediatas
1. TAREFA 008: validação gráfica/desempenho + exportação/validação Windows/Linux.
2. TAREFA 008.1: padronização artística e atualização dos sprites do protagonista.
3. Refinamento do estado `DODGE` durante recuperação.
4. Avaliação da distância efetiva da esquiva.
5. Decidir sobre atualizar GUT 9.6.1 → 9.7.1 (suporte oficial a 4.8; exige autorização) e validar bridge do Godot Editor MCP com servidor ativo.
6. Avaliar contact shadows (Forward+) e demais recursos 4.8 com validação visual/desempenho; nada além da consulta non-allocating foi adotado.

## Limitação da fonte (registrar)
- Consolidação usou `docs/01_GAME_DESIGN.md` do commit `c8c63f9` como fonte histórica disponível no repositório. O pacote externo integral não foi consultado diretamente; não declarar equivalência absoluta com documentos externos não comparados.

## Referências (consultar sob demanda)
- Visão/GDD: `docs/00_GAME_VISION.md`, `docs/01_GAME_DESIGN.md`
- Técnica/sistemas: `docs/02_TECHNICAL_ARCHITECTURE.md`, `docs/03_SYSTEMS.md`
- Planejamento/decisões/progresso: `docs/04_ROADMAP.md`, `docs/05_DECISIONS.md`, `docs/06_PROGRESS.md`
- Arte: `docs/08_ART_DIRECTION.md`, `docs/09_SPRITE_CHECKLIST.md`, `docs/10_TILESET_CHECKLIST.md`, `docs/11_COLOR_PALETTES.md`
- Processo: `AGENTS.md`, `openspec/`
