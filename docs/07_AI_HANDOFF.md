# 07 — Handoff (AI HANDOFF)

> **Status:** `CONFIRMADO` / `PENDENTE` conforme indicado. Compacto para iniciar nova sessão sem reauditar.

## Estado técnico
- Engine: Godot 4.6.2 (projeto 4.6). Executável: `C:\Users\felip\OneDrive\Área de Trabalho\Godot_v4.6.2-stable_win64.exe` (fora do PATH).
- Render: Forward+ / Jolt / `d3d12` (Windows). Vulkan Linux `PENDENTE` validação.
- Cena principal: `res://Scenes/core/main.tscn` → `WorldTest` (`world_test.tscn`) → `Player` (`Player.tscn`) → `CharacterBody3D` + `AnimatedSprite3D` + `Camera3D`.
- Posição canônica: `WorldTest/Player/CharacterBody3D` (D-016). Raiz `Player` = agrupador/spawn.
- Câmera ativa: `Scripts/follow_camera.gd` (dist 7, pitch 35°, yaw 0). `OverviewCamera` inativa (reserva).
- Scripts-chave: `Scripts/player.gd`, `Scripts/player_visual.gd`, `Scripts/follow_camera.gd`, `Scripts/debug/debug_overlay.gd` (F3).
- Locomoção `IMPLEMENTADO` (237 checks): WALK/RUN/CROUCH/DODGE, 8 orientações, cooldown 1,5 s, sem salto. LOC-001/LOC-002 pendentes.

## Ferramentas e política (obrigatória)
- OpenCode v2.4.5; OpenSpec v2.3.0 (`spec-driven`); RTK 1.3.0 integrado (hook comprovado; ganho histórico 17,3%, não garantia total).
- Router do projeto: `.opencode/free-model-router.json` = `{"mode":"off"}` (D-029). Limitação: não bloqueia seleção manual de modelo pago nem caminhos fora do plugin.
- **Política fail-closed:** usar apenas modelos gratuitos aprovados; ao limite/indisponibilidade, trocar manualmente para outro aprovado ou interromper. **Sem fallback pago sem autorização.**
- Modelos aprovados (provisórios): `opencode/deepseek-v4.1-flash-free`, `opencode/iceman-free`. Outros/`stored`/Ollama: só com verificação de gratuidade/adequação.

## Git / base
- `main` sincronizado com `origin/main` em `c8c63f9` (`chore: configure manual free model selection and document tooling`).
- Working tree: 12 docs da TAREFA 006.2/006.2.2 (8 modificados + 4 novos) pendentes de commit/push autorizado.
- Não versionar: `test_output.txt`, `tests/debug_test*.gd*`, `sprites.md` (ver `.gitignore`).

## Estado de implementação
- Implementado: fundação, protótipo 2.5D, locomoção/8 direções/cooldown/F3, OpenSpec, RTK+router config projeto, consolidação GDD v1.1 (docs).
- Não implementado: LOC-001/LOC-002, interação, furtividade, transformação regional, combate ambiental, salvamento/checkpoints, diálogos/moralidade, inventário/progressão, capítulos jogáveis.

## Restrições fundamentais
- Arte final humana; IA só referência/programação. Sem salto. Sem arte final por IA.
- Não inventar decisões de design. Não commitar/push sem autorização (esta tarefa autoriza push final após validações).
- Não alterar gameplay/cenas/assets/testes nesta tarefa documental.

## Pendências imediatas
1. Validar e commitar/pushar os 12 docs da consolidação (esta tarefa).
2. **TAREFA 007 (próxima):** Conclusão da locomoção via OpenSpec, começando por **LOC-001** (esquiva somente no chão), depois LOC-002.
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