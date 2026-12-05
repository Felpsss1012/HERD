# 05 — Registro de Decisões (DECISIONS)

> **Legenda de status:** `CONFIRMADO` — aprovado/implementado conforme instrução · `PROPOSTO` — recomendação técnica aguardando validação · `PENDENTE` — decisão humana necessária.

| ID | Decisão | Status | Justificativa / origem |
|---|---|---|---|
| D-001 | Godot 4.6.x como versão do projeto (instalada: 4.6.2) | `CONFIRMADO` | `project.godot` já exigia 4.6; a instalada é patch compatível. Nenhuma migração feita. |
| D-002 | Renderizador Forward+ | `CONFIRMADO` | Já configurado em `project.godot`; não alterado. |
| D-003 | Motor de física Jolt 3D | `CONFIRMADO` | Já configurado em `project.godot`; não alterado. |
| D-004 | Manter caixa maiúscula das raízes (`Assets/`, `Scenes/`, `Scripts/`) e criar subpastas dentro delas | `PROPOSTO` | Windows é case-insensitive: criaria conflito com Linux (alvo). Evita alterar referências existentes. Normalização para minúsculas = `PENDENTE`. |
| D-005 | Nova cena bootstrap `Scenes/core/main.tscn` como cena principal, instanciando `world_test.tscn` preservado | `PROPOSTO` | Atende à exigência de cena de inicialização sem tocar na cena pré-existente. |
| D-006 | `Player/Camera3D` (`follow_camera.gd`) é a única câmera ativa na execução normal; `OverviewCamera` permanece na árvore, inativa, como reserva para áreas especiais | `CONFIRMADO` (TAREFA 002) | Conflito de câmeras resolvido explicitamente: antes havia duas câmeras potencialmente ativas. Nenhuma câmera foi destruída (D-006 original: `PROPOSTO`). |
| D-007 | Input mínimo (`move_left/right/up/down`, `interact`) mantido; na TAREFA 002 `Scripts/player.gd` passou a usar `move_*` em vez de `ui_*` | `CONFIRMADO` (TAREFA 002) | Exigência da TAREFA 002 (WASD + setas). Ações built-in `ui_*` continuam disponíveis. |
| D-008 | Git local inicializado, `.gitignore` criado e primeiro commit `e14cfab` (TAREFA 001-002.1) | `CONFIRMADO` | O commit inicial foi autorizado e criado. `origin` aponta para `https://github.com/Felpsss1012/HERD.git`, branch `main`. Novos commits e pushes exigem autorização explícita. |
| D-009 | Consolidar integralmente o Game Design v1.1 antes de decisões de design não confirmadas | `PENDENTE` | O pacote de contextualização está em `01_GAME_DESIGN.md`; a consolidação integral será feita em tarefa específica. Não reconstruir por suposição. |
| D-010 | Meta de 30 FPS como referência mínima de desempenho, **sem travar** o jogo em 30 FPS (`max_fps` não definido) | `CONFIRMADO` (TAREFA 002.1) | Travar o FPS mudaria a resposta de input/física sem necessidade. Reafirmado pela instrução da TAREFA 002.1. |
| D-011 | Trabalhar dentro do OneDrive (`Documentos\herd`) | `PENDENTE` | Sincronização do OneDrive pode travar/replicar o cache `.godot/`. Recomenda-se excluir `.godot/` da sincronização ou aceitar o risco. |
| D-012 | Representação visual provisória com `AnimatedSprite3D` (nó já existente em `Player.tscn`), sem billboard | `CONFIRMADO` (TAREFA 002) | `AnimatedSprite3D` suporta `SpriteFrames` com as 4 orientações e `pixel_size` para escala controlada sem deformação. Billboard completo foi descartado porque inclinaria o recorte artificialmente na câmera inclinada. |
| D-013 | Orientação visual em 4 direções por eixo dominante do movimento relativo à câmera; esquerda = `flip_h` do sprite direito | `CONFIRMADO` histórico — **substituída por D-018** (TAREFA 003.1) | Não havia spritesheet próprio para "esquerda"; espelhar preserva a arte existente. A implementação evoluiu para oito setores angulares com histerese. |
| D-014 | Ambiente de teste ampliado em `Scenes/core/main.tscn` (paredes visíveis adicionadas às colisões existentes), preservando `world_test.tscn` | `CONFIRMADO` (TAREFA 002) | Menos arriscado que criar cena nova: mantém a cadeia de cenas da TAREFA 001 e permite verificar visualmente as colisões com paredes. |
| D-015 | Anomalia de transform do `Player/Camera3D` corrigida (transform identidade na cena + `follow_camera.gd` redefine posição/orientação globais a cada frame) | `CONFIRMADO` (TAREFA 002) | Corrige o achado da TAREFA 001 (eixo Z ≈ 59, matriz não ortogonal). A câmera original não foi removida; apenas normalizada e ganhou script de acompanhamento. |
| D-016 | `CharacterBody3D` é a posição canônica do protagonista; a raiz `Player` (`Node3D`) é apenas agrupador de instância (ponto de spawn) | `CONFIRMADO` (TAREFA 002.1) | `move_and_slide()` desloca somente o corpo, então a raiz fica para trás após o movimento — sistemas futuros que leiam a raiz obteriam posição obsoleta. Auditoria sem refatoração (nenhuma inconsistência atual comprovada: câmera, testes e visual já usam o corpo). |
| D-017 | `tests/_visual_probe_temp.gd` (e `.uid`) removido | `CONFIRMADO` (TAREFA 002.1) | Temporário por definição, sem dependentes de código e sem funcionalidade necessária (pressionar inputs automaticamente — o teste manual usa WASD). Remoção autorizada pela TAREFA 002.1. |
| D-018 | Apresentação visual em **oito direções** (setores de 45°) com histerese angular de 5° e espelhamento horizontal para as três direções esquerdas | `CONFIRMADO` (TAREFA 003.1) | Substitui o mapeamento por eixo dominante (D-013). Elimina a alternância involuntária entre cardinais em diagonais; validada manualmente pelo criador. |
| D-019 | Locomoção com corrida, agachamento e esquiva; prioridade esquiva > agachamento > corrida > caminhada > idle | `CONFIRMADO` (TAREFA 003) | Valores atuais do protótipo: 4,0 / 6,8 / 2,0 u/s. Validada por testes automatizados e manualmente. Sujeita a balanceamento. |
| D-020 | `sprint` e `crouch` vinculadas apenas à tecla física (Shift/Ctrl), sem exigir o próprio modificador no evento | `CONFIRMADO` (TAREFA 003.2) | No Windows, o evento da tecla Shift/Ctrl não carrega o próprio flag; exigi-lo impedia a ativação. Correção comprovada pela engine e validada manualmente (antes/depois das direcionais). |
| D-021 | Painel de diagnóstico F3 permanente de desenvolvimento, somente leitura, oculto por padrão e restrito a builds de depuração | `CONFIRMADO` (TAREFA 003.2) | Ferramenta de investigação de input/locomoção; não interfere no gameplay e não deve ser confundida com scripts temporários de teste. |
| D-028 | RTK mantido como integração local de economia de tokens no OpenCode | `CONFIRMADO` (TAREFA 006/006.1) | Plugin local `~/.config/opencode/plugins/rtk.ts` + binário RTK 1.3.0; hook/rewrite comprovado em teste não destrutivo. Economia histórica observada: 17,3% nos comandos contabilizados pelo RTK (`rtk gain`), **não** garantia de economia total/sessão. |
| D-029 | Roteamento automático do `opencode-free-model-router` desabilitado no projeto HERD (`.opencode/free-model-router.json`, `mode: "off"`) | `CONFIRMADO` (TAREFA 006.1) | Mecanismo suportado pelo plugin (config de projeto lida por sessão; `mode` permanece no escopo do projeto; global não sobrescreve `mode`). Reduz risco de comportamento automático inesperado. **Não** impede seleção manual de modelo pago no OpenCode nem cobre outros caminhos fora do plugin. |
| D-030 | Política operacional provisória: seleção manual apenas de modelos gratuitos aprovados; sem fallback pago sem autorização | `CONFIRMADO` (TAREFA 006.1) | Fail-closed operacional: ao atingir limite/indisponibilidade de modelo gratuito aprovado, trocar manualmente para outro aprovado ou interromper. Modelos externos/`stored` não são considerados gratuitos sem verificação de preço/condição. |

## Decisões LOC — Locomoção (aprovadas)

| ID | Decisão | Estado |
|---|---|---|
| LOC-001 | Esquiva somente no chão | `CONFIRMADO` — aprovado; **implementação pendente** |
| LOC-002 | Agachamento reduz velocidade **e altura física** | `CONFIRMADO` — redução de velocidade implementada; **redução de altura física pendente** |
| LOC-003 | Esquiva sem invulnerabilidade | `CONFIRMADO` — nenhuma invulnerabilidade introduzida; requisito preservado para futura integração com combate |
| LOC-004 | Cooldown para impedir spam de esquiva | `CONFIRMADO` — implementado e validado; 1,5 s após o encerramento da fase ativa (inclui a recuperação), configurável |

## Decisões consolidadas de produto e processo

| Decisão | Status | Referência |
|---|---|---|
| Movimentação em oito direções relativa à câmera | `CONFIRMADO` | `00_GAME_VISION.md`, `03_SYSTEMS.md`, D-019 |
| Ausência de salto | `CONFIRMADO` | `01_GAME_DESIGN.md`, `03_SYSTEMS.md` |
| Oito orientações visuais com espelhamento | `CONFIRMADO` | D-018 |
| Arte final produzida por humanos | `CONFIRMADO` | `01_GAME_DESIGN.md` §11 |
| Plataformas-alvo Windows e Linux | `CONFIRMADO` | `00_GAME_VISION.md`, `02_TECHNICAL_ARCHITECTURE.md` |
| Meta de 30 FPS estáveis em hardware modesto | `CONFIRMADO` | D-010 |
| Desenvolvimento incremental com validação antes de avançar | `CONFIRMADO` | `AGENTS.md` |
| Utilização exclusiva de modelos gratuitos | `CONFIRMADO` | Instrução do criador (PROMPT 004) |
| OpenSpec obrigatório para alterações complexas | `CONFIRMADO` — inicializado (v2.3.0, `spec-driven`, TAREFA 005) | `04_ROADMAP.md`, `openspec/` |

## Decisões que NÃO foram tomadas (por regra)

- Qualquer conteúdo de game design ainda não confirmado no pacote de contextualização; a consolidação integral do Game Design v1.1 será feita em tarefa específica.
- Gameplay avançado, assets externos, plugins, reorganização de arquivos pré-existentes.
- **Salto** continua não implementado. Corrida, agachamento, esquiva e oito direções foram implementados nas TAREFAS 003–003.2.
- Furtividade, combate, inventário, NPCs, inimigos e transformação de realidade permanecem fora do escopo atual.
- Commits/push sem autorização.
