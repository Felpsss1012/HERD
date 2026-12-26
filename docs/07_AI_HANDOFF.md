# 07_AI_HANDOFF.md — HERD

## Tarefa / critérios de aceite
- Documentar decisões aprovadas em 26/12/2026 (D-038 a D-042), aplicar o esclarecimento D-043 (save manual não cria checkpoint; checkpoints fixos no respawn), registrar em `06_PROGRESS.md` e commitar/pushar o trabalho pendente com Conventional Commits.
- Critérios: documentos coerentes, contradição marcada `RESOLVIDO`, commits + push no `origin/main`. **Concluído.**

## Modo
Game Designer + Systems Designer + Documenter (sem alteração de código nesta etapa).

## Plano
- [x] Ler handoff e `git status`; inspecionar diffs.
- [x] Aplicar D-043 em `00`/`01`/`02`/`03`/`04`/`05`/`06` e revisar `docs/art`.
- [x] Commits convencionais das tarefas pendentes + push `origin/main`.
- [x] Revisar UTF-8, diff e estado do Git.

## Próxima ação
- Aguardar autorização/OpenSpec próprio para implementar D-038 a D-043 (nada implementado; sprites pendentes). Pendências: regra exata de ativação dos checkpoints fixos; valores de vida/dano/cura e de atordoamento/captura; affordance de `climb_box` sem conflito; cena de gameplay ausente (`GameManager.start_scene` aponta para `res://Scenes/world_test.tscn`, deletado).

## Arquivos alterados nesta tarefa
- Docs: `00_GAME_VISION.md`, `01_GAME_DESIGN.md`, `02_TECHNICAL_ARCHITECTURE.md`, `03_SYSTEMS.md`, `04_ROADMAP.md`, `05_DECISIONS.md`, `06_PROGRESS.md`, `07_AI_HANDOFF.md`, `08_ART_DIRECTION.md`, `09_SPRITE_CHECKLIST.md`, `docs/art/SPRITE_CHECKLIST.md`, `docs/art/sprites.md`, `docs/art/STYLE_GUIDE.md` (este último apenas versionado).
- Commits desta sessão (ver `git log`): `feat(enemies)`, `feat(ui)`, `feat(player)`, `chore(deps)`, `chore(agents)`, `chore(tests)`, `docs`. Push para `origin/main`.
- Não commitados (deixados intactos): `Assets/player/down-idle - Copia.png` (+ `.import`, cópia duplicada) e `__pycache__` das skills.

## Decisões (criador, 26/12/2026)
- D-038: anjos básicos com pontos de patrulha definidos; atordoar/matar por rota.
- D-039: defesa mista B+C (pacifista: aparar/contra-ataque curto e, capturado, empurra e foge; genocida: mata).
- D-040: caderno/save animado com capítulo desenhado, codex por exploração/conversa, notificação no canto superior direito.
- D-041: dano até a morte, respawn em checkpoint fixo, cura com bandagens etc., mochila.
- D-042: `climb_box` aprovado; affordance visível sem conflito em fuga/desafios.
- D-043: save manual (caderno) **não cria checkpoint**; salva a posição exata para reentrar no jogo; checkpoints = pontos específicos e fixos do cenário.

## Testes
- Nenhum teste/validador executado nesta etapa (apenas documentação). Verificados UTF-8 sem BOM dos docs editados e revisão do diff.
- Testes das tarefas de código já registrados em `06_PROGRESS.md` (ex.: GUT 18/18, 207 asserções, na tarefa de 26/12/2026 da tela inicial).

## Problemas / bloqueios
- Sem MCPs expostos. PowerShell (`;`), GODOT_EXE em `C:\Users\felip\OneDrive\Área de Trabalho\Godot_v4.8-stable_win64.exe`.
- `docs/art/` era não rastreado e passou a ser versionado no commit `docs`.
