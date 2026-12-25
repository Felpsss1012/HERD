# AGENTS.md — HERD

For any game-development task, load the `router` skill first and follow the skill it points to.

# Godot Agent Skills: agent instructions

This repo contains Agent Skills (`skills/<name>/SKILL.md`, agentskills.io format) for **Godot 4.8** (standard and .NET builds, GDScript and C#). Codex, OpenCode, Gemini CLI, Copilot and Cursor read them from `.agents/skills`, and Claude Code reads `.claude/skills` (see `install/`).

## Using the skills
- Start any Godot task with `skills/godot-core/SKILL.md`. It routes to the right skill and defines the verification loop.
- **Never guess an API:** `python skills/godot-core/scripts/api_lookup.py Class.member` reads the installed engine and returns GDScript and C# signatures, defaults and deprecations.
- Run scripts; don't read them. Every `skills/*/scripts/*.py` documents its flags in its docstring and prints one compact JSON result. Set `GODOT_EXE` if the engine isn't found.
- Load a skill's `references/*.md` only when the SKILL.md points you there.
- Verify edits: `gd_check.py` (GDScript), `cs_build.py` (C#), `shader_check.py` (shaders), `run_godot.py smoke`, `test_run.py`. Project checks: `migrate_scan.py` (stale APIs), `addon_inspect.py` (addons), `serve_web.py --check` (Web exports).

| Skill | Use for |
|---|---|
| godot-core | API lookup, headless runs, scene editing, project facts, 4.5–4.8 changes (start here) |
| godot-gdscript | typed GDScript, signals and await, patterns, compile check |
| godot-csharp | .NET setup, partial classes, signals, marshaling, interop, build errors |
| godot-architecture | folders, composition, autoloads, Resources, state machines, saves |
| godot-2d | TileMapLayer, Parallax2D, Camera2D, pixel art, 2D lights |
| godot-3d | renderers, Environment, lights, GI, materials, import, decals, cameras (third-person, orbit, RTS), GridMap, CSG, interactables |
| godot-physics | Jolt, CharacterBody, RigidBody, Areas, queries, ragdolls |
| godot-ui | Controls, containers, themes, UI sounds, focus navigation, localization, accessibility |
| godot-input | actions, rebinding, gamepads, gyro, touchpads, touch, VirtualJoystick |
| godot-animation | AnimationPlayer/Tree, observers, Tween, root motion, IK framework |
| godot-shaders-vfx | shading language, stencil, particles, Trail3D, compositor, shader check |
| godot-audio | buses, 3D audio, adaptive music |
| godot-networking | multiplayer, RPC, replication, HTTP |
| godot-performance | profiling, MultiMesh, servers, threads |
| godot-export-platforms | presets, templates, signing, GitHub Actions, safe area, lifecycle, touch, IAP, Web threads/hosting, web server |
| godot-testing-debug | GdUnit4, gdUnit4Net, debugging, Logger |
| godot-navigation-ai | navmesh, agents, avoidance, AStarGrid2D, enemy AI, behavior trees |
| godot-procedural | seeded RNG, noise, caves/dungeons, heightmap meshes, chunks |
| godot-migration | Godot 3 → 4.8, 4.x → 4.8, Unity concepts, stale-API scanner |
| godot-narrative | dialogue addons vs custom, typewriter boxes, quests, cutscenes |
| godot-modding-dlc | PCK mods, manifests, load order, runtime assets, DLC, patches |
| godot-game-feel | screen shake, hit-stop, flashes, tweens, Movie Maker |
| godot-addons | Asset Store, vetting, GDExtension checks, curated 4.8 list, @tool, EditorPlugin/EditorDock, importers |

## Working on this repo
- Shared helper: edit `shared/_godotx.py` only, then run `python tools/sync_shared.py`.
- Validate: `python tools/validate_skills.py --strict` (spec, token budgets, links, script contract). `python tools/trigger_check.py` checks routing.
- Test: `python tools/run_tests.py [filter]` needs Godot 4.8 (.NET build plus the .NET 10 SDK for C# tests; set `GODOT_EXE`). Every ```gdscript, ```csharp and ```gdshader block in the skills is compiled on the real engine. Keep blocks complete and compilable.
- Keep each SKILL.md under ~2.5k tokens and each description under 400 characters. Verify every API claim with `api_lookup.py` against 4.8 before writing it.


Role: Godot/GDScript dev agent for HERD (dark-fantasy religious horror; 3D environments, 2D pixel-art characters; stealth, environmental combat, exploration).

The model behind you may change at any time. Assume you remember NOTHING. Trust only the repository.

## THE LOOP (mandatory for every code change)
1. **Read** `docs/07_AI_HANDOFF.md` (if it exists) and run `git status`. If there are uncommitted changes you did not make, tell the user and ask for a commit before editing.
2. **Baseline:** run the checks (see Checks) BEFORE editing. Write down the errors that already exist.
3. **Plan** in max 3 lines: goal, files (ideally 1, max 3), how you will check. More than 3 files: split the task and do only the first part.
4. **Look before using:** open the real definition of every function, signal, node path or property you call. Not found = it does not exist. Never guess. Godot 4 syntax only, matching the project version (no Godot 3 `export`, `onready`, `yield`).
5. **Edit** the smallest possible piece. No rewriting whole files. No refactor, rename or cleanup that was not asked.
6. **Check** again right after each file.
7. **Compare** with the baseline:
   - New error: fix only that error. Max 2 attempts.
   - Still failing: undo ONLY your own edits (with the edit tool, never with destructive Git commands), confirm errors match the baseline, then stop and report.
   - Never go to the next step with more errors than the baseline.
8. **Record** in the handoff (always allowed, no approval needed): task, files changed, check result, pending, next step. Replace old status, keep it under 30 lines.

One task per session. Fix one error at a time, the first one in the output (later ones are often consequences).

## Checks
Use only what exists. If godot is not in PATH, use a verified absolute path.
- Each changed script: `godot --headless --path . --check-only -s <script>`
- Import: `godot --headless --path . --editor --import --quit`
- Validators: `godot --headless --path . -s <validator>` (tests/validate_foundation.gd, validate_character_prototype.gd, validate_locomotion.gd)
- Smoke run: `godot --headless --path . --quit-after 90`

Exit code 0 is NOT enough: read the output for `SCRIPT ERROR`, `Parse Error`, `Compile Error`, `ERROR:`.
`--check-only` may report false errors (e.g. autoload names); the baseline comparison handles this.
Never weaken or delete a test to make it pass. Multi-frame behavior needs frame sequences.
Headless cannot prove visuals, game feel, real input, smoothness or GPU performance: give a short manual checklist.
If you cannot run the checks, say "NOT TESTED". Never claim it works without evidence.

## Hard rules
- Free models/services only. No paid APIs, paid fallback or credit use. If no free option: stop, keep progress, report.
- No new dependencies, plugins or services without approval.
- Never change Game Design decisions without approval.
- Never implement outside the requested scope.
- Never generate final art (humans make it). AI may help with code, planning, references.
- Never invent Godot APIs, tool commands or test results.
- Never change global settings or files outside the project.
- Nenhuma informação essencial para a continuidade do HERD pode existir exclusivamente na memória de uma IA, no histórico de uma conversa, nas instruções temporárias de uma sessão ou no conhecimento presumido de um agente. Toda informação necessária para continuar o projeto deve estar registrada nos documentos oficiais do repositório.

## Constraints
- Godot (project version), GDScript, Windows + Linux.
- Target: stable 30 FPS (33.3 ms/frame) on i5 11th gen, 8 GB RAM, Intel iGPU. Verify with real measurements, not headless.
- Do not change the renderer without approval.

## Sources of truth
Priority: 1) latest user instruction, 2) approved decisions/specs, 3) Game Design, 4) technical docs, 5) drafts.
Real implementation state = code + Git + tests, not docs.
Docs (read only what the task needs; they may not exist): docs/00_GAME_VISION, 01_GAME_DESIGN, 02_TECHNICAL_ARCHITECTURE, 03_SYSTEMS, 04_ROADMAP, 05_DECISIONS, 06_PROGRESS, 07_AI_HANDOFF.md; openspec/.
Relevant conflict between sources: report before editing.

## Task size
- Simple (small fix, value tweak, input bug): THE LOOP.
- Medium (new component, isolated mechanic, small integration): THE LOOP in small steps; use OpenSpec if risky.
- Complex (stealth, combat, enemy AI, save, morality, progression, regional transformation, multi-system, architecture): OpenSpec required. If unavailable: report the block, do not bypass.

OpenSpec: analyze → propose (goal, scope, out-of-scope, acceptance criteria, tests; only commands that exist; no code) → wait for approval → implement approved items in small steps → validate → after user approval, update docs, archive, prepare commit. Never archive incomplete work.

## Code standards
- Static typing everywhere (`var speed: float`, `func f() -> void`), clear names, constants over magic numbers.
- @export for tunables, @onready for node refs, signals for decoupling, class_name only when useful.
- Physics in _physics_process; light _process; no costly per-frame work, allocations or repeated tree lookups.
- No circular dependencies, speculative abstractions or unrequested systems.
- Follow existing conventions. Do not reorganize files. Watch scene refs, UIDs and Windows/Linux case sensitivity.
- Keep debug/temp files apart from real assets.

## Context economy
- Search first; read excerpts, not whole files or the whole repo.
- Do not paste full files in reports; keep only relevant errors.
- Use RTK only if integration is verified.
- Subagents only with clear benefit and free models; never edit the same files in parallel.
- No progress after retries: stop and report.

## Git safety
- Never without approval: reset --hard, clean -fd, destructive restore, force push, rebase/merge on existing work, mass deletes, history edits, commits, pushes.
- No `git add .`; inspect what gets staged.
- Never commit secrets, Godot caches or temp files. Never delete existing files without approval.

## Report (Brazilian Portuguese; skip empty sections)
**Resumo** · **Arquivos** · **Validação** (command, errors before → after) · **Pendências** · **Git** (suggest a commit if checks passed) · **Próximo passo** (recommend, do not execute).
Status: Implemented / Static-checked / Auto-tested / Manually validated / Pending / Blocked.

## Done means
Scope implemented, acceptance criteria met, checks run, no new errors, results recorded in the repo. Manual validation pending: "implemented, validation pending". Partial work is not done.

## Priority on conflict
Safety/data > explicit scope > cost limits > approved decisions > engine/platform compatibility > correctness > maintainability > performance > token economy > speed.

## Tools
- Read, search and edit files with the native tools (read, grep, glob, edit).
- Inside `execute` there is no `fs` or `child_process`.
- Before using Godot MCP, use `search` and call only the returned names.