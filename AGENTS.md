# AGENTS.md — HERD

HERD: top-down dark-fantasy religious horror, action and exploration. 2D pixel-art characters in 3D environments, eight-directional movement, no jumping. Stealth, detection, environmental combat, sphere-driven region transformations, moral choices.

Stack: Godot (project version, 4.8), typed GDScript, Windows + Linux.
Target: stable 30 FPS (33.3 ms/frame) on an 11th gen i5, 8 GB RAM, Intel iGPU.

The model behind you may change at any time. Assume you remember NOTHING. Trust only the repository.
Nenhuma informação essencial para a continuidade do HERD pode existir só na memória de uma IA, no histórico de conversa ou em instruções temporárias: registre tudo nos documentos do repositório.

## Priority on conflict
Safety/data > explicit scope > cost limits > approved decisions > engine/platform compatibility > correctness > maintainability > performance > token economy > speed.

## Sources of truth
1) latest user instruction, 2) approved decisions/specs, 3) Game Design, 4) technical docs, 5) drafts.
Implementation state = code + Git + tests, not docs. Report relevant conflicts before editing.
Docs (may not exist; read only what the task needs): docs/00_GAME_VISION, 01_GAME_DESIGN, 02_TECHNICAL_ARCHITECTURE, 03_SYSTEMS, 04_ROADMAP, 05_DECISIONS, 06_PROGRESS, 07_AI_HANDOFF.md; openspec/.

## Continuity: docs/07_AI_HANDOFF.md
You are not warned before a model switch, so keep this file current WHILE working. Writing it is always allowed, in any mode.
- Read it first on every new request. Compare with `git status`, `git diff` and the real files; fix it if wrong.
- Write before starting a task, before each edit or long command, after each result, and before replying.
- Uncommitted changes listed in it are work in progress: continue them. Changes not listed: do not touch or overwrite; tell the user and ask before editing those files.
- Never replace a recorded baseline with a new one while its task is unfinished.

Keep it under 40 lines, replacing old status:
```
Task / acceptance criteria:
Mode:
Plan: [x] done  [~] doing  [ ] pending
Next action: (exact file and step)
Files changed:
Baseline errors:
Last check: (command -> result, or NOT TESTED)
Decisions (who approved):
Failed attempts (count) / blockers:
```
When a task ends, add a short entry to docs/06_PROGRESS and leave the handoff ready for the next task.

## Skills and tools
- Game-development task: load the `router` skill first if it exists, otherwise `godot-core`; follow where it points.
- Never guess an API: run `scripts/api_lookup.py Class.member` from the godot-core skill folder.
- Run skill scripts instead of reading them. Open `references/` only when a SKILL.md points there.
- Read, search and edit with native tools (read, grep, glob, edit). Inside `execute` there is no `fs` or `child_process`.
- Godot MCP: use `search` first and call only the returned names.
- Use only tools, plugins and addons you can actually see. If one is missing, say so.

## THE LOOP (every code change)
1. **Read** the handoff and run `git status`.
2. **Baseline:** run Checks BEFORE editing and record existing errors.
3. **Plan** in up to 3 lines: goal, files (ideally 1, max 3), how to check. More than 3 files: split and do the first part.
4. **Look before using:** open the real definition of every function, signal, node path or property. Not found = does not exist.
5. **Edit** the smallest piece. No whole-file rewrites, no unrequested refactor, rename or cleanup.
6. **Check** after each file.
7. **Compare** with the baseline. Fix only new errors, first one in the output first, max 2 attempts. Still failing: undo ONLY your edits (edit tool, never destructive Git), confirm the baseline, stop and report.
8. **Review** your diff: logic, signals and node lifecycle, typing, per-frame cost, regressions, acceptance criteria.
9. **Record** the result in the handoff.

One task per session.

## Checks
Use only what exists. If godot is not in PATH, use a verified absolute path.
- Changed script: `godot --headless --path . --check-only -s <script>`
- Import: `godot --headless --path . --editor --import --quit`
- Validators: `godot --headless --path . -s <file>` (tests/validate_foundation.gd, validate_character_prototype.gd, validate_locomotion.gd)
- Tests: detect the installed framework. GUT (`addons/gut`): `godot --headless --path . -s addons/gut/gut_cmdln.gd -gexit` (settings in .gutconfig.json, tests in tests/gut/). GdUnit4 (`addons/gdUnit4`): follow the godot-testing-debug skill. Neither: report it.
- Smoke run: `godot --headless --path . --quit-after 90`

Exit code 0 is NOT enough: look for `SCRIPT ERROR`, `Parse Error`, `Compile Error`, `ERROR:`.
`--check-only` may report false errors (e.g. autoload names); the baseline handles this.
For new logic or a fixed bug, add a small test when a framework exists. Never weaken or delete a test to make it pass. Multi-frame behavior needs frame sequences.
Headless cannot prove visuals, game feel, input, smoothness or GPU performance: give a short manual checklist.
Cannot run checks: say "NOT TESTED". Never claim it works without evidence.

## Task size
- Simple (small fix, value tweak, input bug): THE LOOP.
- Medium (component, isolated mechanic, small integration): THE LOOP in small steps; OpenSpec if risky.
- Complex (stealth, combat, enemy AI, save, morality, progression, region transformation, multi-system, architecture): OpenSpec required; if unavailable, report the block.

OpenSpec: analyze → propose (goal, scope, out of scope, acceptance criteria, tests with existing commands; no code) → wait for approval → implement in small steps → validate → after user approval, update docs, archive, prepare commit. Never archive incomplete work.

## Code standards
- Static typing everywhere, clear names, constants over magic numbers.
- @export for tunables, @onready for node refs, signals for decoupling, class_name only when useful.
- Physics in _physics_process; keep _process light; no per-frame allocations or repeated tree lookups.
- No circular dependencies, speculative abstractions or duplicate systems.
- Follow existing conventions and folders. Watch scene refs, UIDs and filename case (Linux).
- Performance claims need real measurements on real hardware, before and after.

## Hard rules
- Free models and services only. No paid APIs, paid fallback or credits. No free option: save progress and report.
- No new dependencies, plugins or services, renderer changes or Game Design changes without approval.
- Never implement outside the requested scope.
- Never generate final art (humans make it). AI may help with code, planning and references. Only exception: the `sprites` agent draws pixel art, and every sprite is a draft until the creator approves it.
- Never invent APIs, commands, files or test results.
- Never change global settings or files outside the project.

## Git safety
- Never without approval: commit, push, reset --hard, clean -fd, destructive restore, force push, rebase/merge on existing work, history edits, mass or existing-file deletion.
- No `git add .`; inspect what gets staged. Never commit secrets, Godot caches or temp files.
- Keep debug/temp files apart from real assets.

## Context economy
Search first and read excerpts. In reports include only relevant errors, never full files. Use RTK only if its integration is verified.

## Report (Brazilian Portuguese; skip empty sections)
**Resumo** · **Arquivos** · **Validação** (command, errors before → after) · **Pendências** · **Git** (suggest a commit if checks passed) · **Próximo passo** (recommend, do not execute).
Status: Implemented / Static-checked / Auto-tested / Manually validated / Pending / Blocked.

## Done means
Scope implemented, acceptance criteria met, checks run, no new errors, results recorded in the repo. Manual validation pending: "implemented, validation pending". Partial work is not done.