# 07 — Handoff para o próximo agente (AI HANDOFF)

> **Legenda de status:** `CONFIRMADO` · `PROPOSTO` · `PENDENTE`.
> Documento compacto para iniciar uma nova sessão sem repetir diagnósticos anteriores.

## 1. Estado atual

- Engine: **Godot 4.6.2** (projeto exige 4.6). Executável: `C:\Users\felip\OneDrive\Área de Trabalho\Godot_v4.6.2-stable_win64.exe` (fora do PATH).
- Renderizador Forward+, física Jolt, driver `d3d12` no Windows. Nenhuma alteração de renderizador nas TAREFAS 003–006.1.
- **Locomoção concluída e validada**: caminhada, corrida, agachamento, esquiva, máquina de estados, oito orientações visuais e cooldown.
- **Sem salto**. Sem combate, furtividade, inventário, NPCs, inimigos ou transformação de realidade.
- **OpenSpec**: inicializado e versionado (v2.3.0, schema `spec-driven`, skills em `.agents/skills/`, config em `openspec/config.yaml`).
- **Git**: `main` sincronizado com `origin/main` em `07ce461` (`chore: initialize OpenSpec development workflow`).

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

## 4. Ferramentas e política de modelos (TAREFA 006/006.1)

- **OpenCode**: v2.4.5. Plugins globais detectados: `opencode-free-model-router` e `rtk` (não modificados).
- **RTK**: v1.3.0 integrado ao OpenCode por plugin local (`~/.config/opencode/plugins/rtk.ts`); hook `rtk hook opencode` comprovado em teste não destrutivo. Economia histórica observada: **17,3%** nos comandos contabilizados (`rtk gain`) — **não** é garantia de economia total.
- **Free Model Router**: suporta apenas `opencode` (Zen) e `opencode-go`; não roteia outros provedores. Config de projeto criada: `.opencode/free-model-router.json` = `{"mode":"off"}` (desabilita roteamento automático do plugin no HERD). Precedência (código do plugin): projeto define `mode`; global não sobrescreve `mode`; `/free on|off|auto` é estado de sessão em memória.
- **Política operacional (provisória, fail-closed)**: seleção manual apenas de modelos gratuitos aprovados. Ao atingir limite, trocar manualmente para outro aprovado ou interromper. **Sem fallback pago sem autorização.** Modelos `stored`/externos não são considerados gratuitos sem verificação de preço/condição.
- **Modelos aprovados para seleção manual (provisórios)**: `opencode/deepseek-v4.1-flash-free`, `opencode/iceman-free`. Outros modelos free OpenCode: candidatos condicionais (verificar gratuidade/limites/ZDR antes de uso automático).
- **Ollama local**: v0.40.19 disponível (7 modelos pequenos instalados; `ollama/*` visíveis no OpenCode). Candidatos apenas para tarefas leves; adequação para agentes/tool-calling **não comprovada**. Não baixar modelos.
- **Risco residual**: `mode: off` no plugin não impede seleção manual de modelo pago no OpenCode nem cobre modelos auxiliares/subagentes/caminhos fora do plugin. Segurança financeira absoluta não é garantida tecnicamente.

## 5. Validação

```powershell
$godot = "C:\Users\felip\OneDrive\Área de Trabalho\Godot_v4.6.2-stable_win64.exe"
& $godot --headless --path . --editor --import --quit
& $godot --headless --path . -s res://tests/validate_foundation.gd
& $godot --headless --path . -s res://tests/validate_character_prototype.gd
& $godot --headless --path . -s res://tests/validate_locomotion.gd
& $godot --headless --path . --quit-after 90
```

- Fundação: **28 OK**, exit 0. Protótipo: **42 OK**. Locomoção: **167 OK**. **Total: 237**.
- Validação manual do criador aprovada (locomoção, cooldown, F3, oito orientações). **Velocidade exata da corrida não medida manualmente**.

## 6. Estado do Git

- Branch `main`; HEAD `07ce461`; `origin/main` em `07ce461` (sincronizado).
- Remoto: `https://github.com/Felpsss1012/HERD.git`.
- Working tree pode conter alterações locais da TAREFA 006.1 (docs + `.opencode/free-model-router.json`) **não commitadas**.
- **Não versionar** (regras no `.gitignore`): `test_output.txt`, `tests/debug_test*.gd`, `tests/debug_test*.gd.uid`, `sprites.md`.

## 7. Pendências

1. Revisar/commitar alterações da TAREFA 006.1 (somente após autorização).
2. **006.2** — Consolidar integralmente o Game Design v1.1 (tarefa específica; preservar).
3. **LOC-001** — esquiva somente no chão (via OpenSpec).
4. **LOC-002** — redução física de altura do colisor ao agachar (via OpenSpec).
5. **008.1** — Padronização artística e integração dos sprites (arte final humana; preservar).
6. Refinar o estado `DODGE` durante a recuperação (avaliar `RECOVERY`).
7. Avaliar a distância efetiva da esquiva.
8. Validar desempenho gráfico (meta 30 FPS), exportação Windows/Linux e execução em Linux.

## 8. Convenções e cuidados

- Responder em português brasileiro; seguir `AGENTS.md`.
- Alterações complexas passam pelo OpenSpec: `openspec-propose` → revisão humana → `openspec-apply-change` → validação → `openspec-archive-change`.
- Não inventar decisões de game design. Não commitar/push sem autorização. Não executar operações destrutivas.
- Não usar `git add .`. Não versionar credenciais/tokens/caches.
- `world_test.tscn`: `StaticBody3D.collision_mask = 2` e player em `collision_layer = 2` — arranjo pré-existente.

## 9. Próxima ação recomendada

Após autorização do criador: revisar e commitar as alterações da TAREFA 006.1 (`.opencode/free-model-router.json` + docs atualizados). Em seguida, priorizar **006.2** (consolidação do Game Design v1.1) ou iniciar **LOC-001** via OpenSpec, conforme decisão do criador.