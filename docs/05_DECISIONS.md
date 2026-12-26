# 05 — Registro de Decisões (DECISIONS)

> **Legenda de status:** `CONFIRMADO` — aprovado/implementado conforme instrução · `PROPOSTO` — recomendação técnica aguardando validação · `PENDENTE` — decisão humana necessária.
> Consolidação após TAREFA 006.2. Não duplicar decisões. Identificar contradições. Não atribuir status aprovado a sugestões.

---

## Decisões Técnicas e de Projeto

| ID | Decisão | Status | Justificativa / Origem |
|---|---|---|---|
| D-001 | Godot 4.8.x como versão do projeto (migrada de 4.6.x em 18/12/2026) | `CONFIRMADO` | `config/features` atualizado para `"4.8"`; 4.8 Stable validada em headless; 4.6.2 mantida instalada. |
| D-002 | Renderizador Forward+ | `CONFIRMADO` | Já configurado em `project.godot`; não alterado. |
| D-003 | Motor de física Jolt 3D | `CONFIRMADO` | Já configurado em `project.godot`; não alterado. |
| D-004 | Manter caixa maiúscula das raízes (`Assets/`, `Scenes/`, `Scripts/`) e criar subpastas dentro delas | `PROPOSTO` | Windows é case-insensitive: criaria conflito com Linux (alvo). Evita alterar referências existentes. Normalização para minúsculas = `PENDENTE`. |
| D-005 | Nova cena bootstrap `Scenes/core/main.tscn` como cena principal, instanciando `world_test.tscn` preservado | `PROPOSTO` | Atende à exigência de cena de inicialização sem tocar na cena pré-existente. |
| D-006 | `Player/Camera3D` (`follow_camera.gd`) é a única câmera ativa na execução normal; `OverviewCamera` permanece na árvore, inativa, como reserva para áreas especiais | `CONFIRMADO` (TAREFA 002) | Conflito de câmeras resolvido explicitamente: antes havia duas câmeras potencialmente ativas. Nenhuma câmera foi destruída (D-006 original: `PROPOSTO`). |
| D-007 | Input mínimo (`move_left/right/up/down`, `interact`) mantido; na TAREFA 002 `Scripts/player.gd` passou a usar `move_*` em vez de `ui_*` | `CONFIRMADO` (TAREFA 002) | Exigência da TAREFA 002 (WASD + setas). Ações built-in `ui_*` continuam disponíveis. |
| D-008 | Git local inicializado, `.gitignore` criado e primeiro commit `e14cfab` (TAREFA 001-002.1) | `CONFIRMADO` | O commit inicial foi autorizado e criado. `origin` aponta para `https://github.com/Felpsss1012/HERD.git`, branch `main`. Novos commits e pushes exigem autorização explícita. |
| D-009 | Consolidar integralmente o Game Design v1.1 antes de decisões de design não confirmadas | `CONFIRMADO` (TAREFA 006.2) | O pacote de contextualização estava em `01_GAME_DESIGN.md`; a consolidação integral foi feita nesta tarefa. Não reconstruir por suposição. |
| D-010 | Meta de 30 FPS como referência mínima de desempenho, **sem travar** o jogo em 30 FPS (`max_fps` não definido) | `CONFIRMADO` (TAREFA 002.1) | Travar o FPS mudaria a resposta de input/física sem necessidade. Reafirmado pela instrução da TAREFA 002.1. |
| D-011 | Trabalhar dentro do OneDrive (`Documentos\herd`) | `PENDENTE` | Sincronização do OneDrive pode travar/replicar o cache `.godot/`. Recomenda-se excluir `.godot/` da sincronização ou aceitar o risco. |
| D-012 | Representação visual provisória com `AnimatedSprite3D` (nó já existente em `Player.tscn`), sem billboard | `CONFIRMADO` (TAREFA 002) | `AnimatedSprite3D` suporta `SpriteFrames` com as 4 orientações e `pixel_size` para escala controlada sem deformação. Billboard completo descartado porque inclinaria o recorte artificialmente na câmera inclinada. |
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
| D-031 | OpenSpec inicializado na raiz do HERD (v2.3.0, schema `spec-driven`, skills em `.agents/skills/`) | `CONFIRMADO` (TAREFA 005) | `openspec init --tools opencode --scope project --no-copilot-cloud --no-animation`. Obrigatório para alterações complexas. ID atribuído acima do maior ID do commit base (D-030) para evitar conflito com histórico. |
| D-032 | Game Design v1.1 consolidado integralmente (narrativa, sistemas, arte, checklists, paletas) | `CONFIRMADO` (TAREFA 006.2) | Decisões confirmadas transferidas para `01_GAME_DESIGN.md`, `08_ART_DIRECTION.md`, `09_SPRITE_CHECKLIST.md`, `10_TILESET_CHECKLIST.md`, `11_COLOR_PALETTES.md`. Sugestões do checklist artístico mantidas como `CANDIDATO`/`DEPENDENTE`. Consolidação usou `docs/01_GAME_DESIGN.md` do commit `c8c63f9` como fonte histórica disponível no repositório; pacote externo integral não consultado diretamente. ID atribuído acima do maior ID do commit base (D-030). |
| D-033 | Caso H da LOC-001: esquiva iniciada no chão ao cruzar borda de plataforma | `CONFIRMADO` (TAREFA 007.2) | Alternativa A aprovada pelo usuário: a fase ativa continua até o término normal; a gravidade permanece ativa; recuperação e cooldown são preservados; nenhuma nova esquiva é permitida no ar. |
| D-034 | LOC-002 (agachamento físico): decisões A–H aprovadas, implementadas e validadas manualmente | `CONFIRMADO` (TAREFA 007.5) | Decisões aprovadas (significados preservados): **A=0.9 m** (altura colisor agachado; provisória/configurável); **B=instant** (transição instantânea no mesmo frame de física); **C=stay** (soltar Ctrl sob obstáculo baixo mantém agachado sem overlap/teleporte); **D=auto** (recupera espaço → levanta automaticamente se Ctrl não pressionado; se Ctrl pressionado permanece agachado); **E=allow** (pode iniciar esquiva agachado se LOC-001 satisfeita; sem nova restrição); **F=keep** (durante esquiva mantém postura física atual; não agacha/levanta automaticamente); **G=keep** (queda/aterrissagem mantém postura; sem levantar no ar; reavalia no chão com espaço livre e sem Ctrl); **H=separate** (estado lógico separado da postura física; indicadores `is_physically_crouched`/`is_forced_crouched`/altura; movimento forçado agachado resolve como CROUCH 2,0 u/s). Preserva LOC-001/003/004. Evidência automatizada: 4 validadores 333/333 + 14 testes GUT/200 asserções (LOC-002 9/85). Validação manual: aprovada pelo usuário. |
| D-035 | Migração para Godot 4.8 Stable: `config/features` → `"4.8"` e sonda de headroom (`player.gd::_has_stand_clearance`) usando `PhysicsDirectSpaceState3D.intersect_shape_into()` com `PhysicsIntersectShapeResult3D` reutilizado (`max_intersections = 1`) | `CONFIRMADO` (18/12/2026) | API non-allocating nativa da 4.8 (elimina `Array`/`Dictionary` por passo quando agachado sob obstáculo/tentando levantar), mesma semântica do `intersect_shape(..., 1)`. Nenhuma cena/script removido ou recriado; normalizações automáticas de cenas/imports/GUT feitas pelo editor 4.8 foram revertidas para manter diff mínimo e GUT 9.6.1 intacto. Exige Godot 4.8+. Working tree sem commit/push. |
| D-036 | Manter GUT 9.6.1 e Godot Editor MCP `2026.12.11` sem substituição | `CONFIRMADO` (18/12/2026) | Instrução explícita de não remover/substituir addons. GUT 9.6.1 testado via CLI na 4.8 (14/14, 200 asserções, exit 0), mas declara suporte oficial só até 4.6.x e o editor alerta para atualizar a 9.7.1 (decisão `PENDENTE` na tabela abaixo). |

| D-037 | O agente `sprites` pode desenhar arte para o jogo; todo sprite é rascunho até o criador aprovar. Demais agentes seguem sem gerar arte | `CONFIRMADO` (criador, 25/12/2026) | Substitui, só para este agente, as regras de arte exclusivamente humana em 00, 01, 04, 08 e neste registro. |
| D-038 | Anjos comuns são **inimigos básicos** distribuídos pelo cenário de forma escolhida, com **pontos de patrulha definidos**; o protagonista pode **atordoá-los** ou **matá-los** conforme o desenrolar do personagem/rota | `CONFIRMADO` (criador, 26/12/2026) | Posicionamento e patrulhas definidos pelo level design; atordoar e matar aprovados, com uso dependente da rota. Mantém anjos cruéis/obedientes e alguns aliados secretos. Valores e regras exatas `PENDENTE`. |
| D-039 | Captura e defesa por rota: mistura dos modelos **B** (rota pacifista) e **C** (rota genocida) | `CONFIRMADO` (criador, 26/12/2026) | Rota pacifista (B): defesa/aparar com objeto e contra-ataque curto sem matar; quando capturado, **empurra o inimigo e foge**. Rota genocida (C): faca/corpo a corpo contra anjos comuns; quando capturado, **mata**. Foco permanece em furtividade, puzzles e ambiente (sem combate direto poderoso). |
| D-040 | Salvamento em **caderno**: capítulo atual "desenhado", animação de save, codex de anjos/NPCs etc. liberado só por exploração e conversa, com **notificação no canto superior direito** ao descobrir algo novo | `CONFIRMADO` (criador, 26/12/2026) | O save exibe o desenho do capítulo e toca animação de save; informações do caderno só aparecem após explorar o mapa/conversar. O save salva a posição exata do personagem para reentrada ao sair/voltar ao jogo e **não cria checkpoint** (esclarecido em D-043). |
| D-041 | Vida, dano até a morte e retorno ao checkpoint ativado mais recente (ponto fixo); causas: ataques de anjos, NPCs maldosos, animais etc.; cura com bandagens etc.; **mochila** para itens | `CONFIRMADO` (criador, 26/12/2026) | Personagem sofre dano até morrer e volta ao checkpoint ativado mais recente (ponto específico e fixo); bandagens e similares curam; mochila guarda itens. Save manual não interfere no respawn (D-043). Valores de vida/dano/cura `PENDENTE`. |
| D-042 | `climb_box` (subir em caixas) aprovado; a forma de subir ou puxar a caixa deve ser **visível/legível** e não conflitar com fuga ou desafios | `CONFIRMADO` (criador, 26/12/2026) | Affordance de interação precisa ser claramente percebida e priorizada sem conflito durante perseguições/fugas e puzzles/desafios. Implementação exige OpenSpec próprio. |
| D-043 | Esclarecimento save manual × checkpoint: o save manual (caderno) **não cria checkpoint**; salva apenas o personagem no local exato onde estava para o jogador voltar ali ao sair e reentrar no jogo. Checkpoints são **pontos específicos e fixos** do cenário, usados no respawn após a morte | `CONFIRMADO` (criador, 26/12/2026) | Resolve a contradição entre save manual e checkpoint. Regra exata de ativação dos checkpoints permanece `PENDENTE`. |

---

## Decisões LOC — Locomoção (aprovadas)

| ID | Decisão | Estado |
|---|---|---|
| LOC-001 | Esquiva somente no chão | `IMPLEMENTADO` — validado automatizada e manualmente (TAREFA 007.2); Caso H Alternativa A (D-033); change OpenSpec arquivada |
| LOC-002 | Agachamento reduz velocidade **e altura física** | `IMPLEMENTADO` — velocidade implementada (TAREFA 003); altura física implementada (TAREFA 007.5, decisões A–H/D-034). Validação automatizada aprovada e validação manual aprovada pelo usuário. |
| LOC-003 | Esquiva sem invulnerabilidade | `CONFIRMADO` — nenhuma invulnerabilidade introduzida; requisito preservado para futura integração com combate |
| LOC-004 | Cooldown para impedir spam de esquiva | `CONFIRMADO` — implementado e validado; 1,5 s após o encerramento da fase ativa (inclui a recuperação), configurável |

---

## Decisões Consolidadas de Produto e Processo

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
| Roteador automático desabilitado no projeto (`mode: off`) | `CONFIRMADO` | D-023 |
| Seleção manual de modelos gratuitos aprovados (fail-closed) | `CONFIRMADO` | D-024 |

---

## Decisões que NÃO Foram Tomadas (por regra)

- Qualquer conteúdo de game design ainda não confirmado no pacote de contextualização (já consolidado na TAREFA 006.2).
- Gameplay avançado, assets externos, plugins, reorganização de arquivos pré-existentes.
- **Salto** continua não implementado. Corrida, agachamento, esquiva e oito direções foram implementados nas TAREFAS 003–003.2.
- Furtividade, combate, inventário, NPCs, inimigos e transformação de realidade permanecem fora do escopo implementado (sistemas previstos em `03_SYSTEMS.md`).
- Commits/push sem autorização.
- Arte final gerada por IA (proibido — apenas referências/programação).
- Desenvolvimento de roteador próprio como requisito obrigatório para continuar o HERD.
- Normalização de pastas para minúsculas (D-004 permanece `PROPOSTO`).
- Adoção de recursos 4.8 sem caso de uso/benefício comprovado (`Trail3D`, `AnimationNodeObservers`, texture streaming, `RigidBody.get_velocity_at_position`, contact shadows); apenas a consulta non-allocating de headroom foi adotada (D-035).
- Definição final de: resolução sprites, frames por animação, quais personagens usam 8 direções completas vs. espelhamento, renderizador definitivo, perfis gráficos, sombras, pipeline artístico, licenças assets.

---

## Contradições Identificadas

| Item | Descrição | Resolução / Status |
|---|---|---|
| D-004 vs. prática Linux | Caixa maiúscula nas raízes pode causar problemas no Linux (case-sensitive) | Mantido como `PROPOSTO`; normalização = `PENDENTE` (exige refatoração) |
| GDD §5 "8 direções" vs. D-013 original "4 direções" | D-013 substituída por D-018 (8 direções implementadas) | Resolvido: D-018 `CONFIRMADO` |
| GDD §9 "save manual não cria checkpoint" vs. prática comum | Design explícito: save manual = reaparece onde salvou; checkpoint só na derrota | `CONFIRMADO` no GDD; implementação `PENDENTE_IMPL` |
| GDD §9 "save manual = reaparece onde salvou" vs. relato "volta ao checkpoint mais recente que salvou" | Save em caderno (D-040) e retorno pós-morte ao checkpoint (D-041) | `RESOLVIDO` (D-043, criador, 26/12/2026): o save manual não cria checkpoint e só salva a posição exata para reentrada; o respawn após morte usa apenas checkpoints específicos e fixos |
| GDD §7 "esfera de retorno" vs. "terreno some sob protagonista" | Pendência crítica não resolvida | `PENDENTE` — requer design técnico antes de implementação |
| Checklist artístico sugere muitos inimigos/itens vs. GDD não confirma | Checklist = sugestões (`CANDIDATO`/`DEPENDENTE`); GDD = requisitos confirmados | Separados em documentos distintos (`09_SPRITE_CHECKLIST.md` vs `01_GAME_DESIGN.md`) |
| Paletas de cores em `sprites.md` vs. aprovação artística | Paletas = `SUGESTÃO` até aprovação | `11_COLOR_PALETTES.md` marca todas como `SUGESTÃO` |

---

## Pendências de Decisão (para próximas tarefas)

| Área | Decisão Necessária | Referência |
|---|---|---|
| **Arte** | Resolução padrão dos sprites (ex.: 32×64, 64×128) | TAREFA 008.1 |
| **Arte** | Quantidade de frames por animação por tipo | TAREFA 008.1 |
| **Arte** | Quais personagens usam 8 direções completas vs. espelhamento vs. billboard | TAREFA 008.1 |
| **Arte** | Tamanho de tiles/texturas para materiais 3D | TAREFA 008.1 |
| **Arte** | Renderizador definitivo / perfis gráficos baixo/médio/alto | TAREFA 011 |
| **Arte** | Tratamento pixel art (mipmaps, anisotropia) | TAREFA 011 |
| **Arte** | Sombras (tempo real vs. baked vs. projetadas) | TAREFA 011 |
| **Arte** | Pipeline importação (naming, pastas em `Assets/`) | TAREFA 008.1 |
| **Design** | Progressão por mecânicas (sem XP/níveis); vida/dano/cura, mochila e caderno agora confirmados (D-040/D-041): detalhar valores e regras | GDD §3, §8 |
| **Design** | Lista definitiva de arcanjos e capítulos | GDD §4 |
| **Design** | Como arcanjos poupados repercutem | GDD §6 |
| **Design** | Regras de atordoamento/morte de anjos e de captura/defesa por rota (D-038/D-039); quais inimigos comuns são poupáveis | GDD §6 |
| **Design** | Regra exata de ativação dos checkpoints fixos (D-043); save manual já esclarecido (salva só a posição exata, não cria checkpoint) | GDD §8 |
| **Design** | Affordance de subir/puxar caixas sem conflito em fuga/desafios (D-042) | GDD §4, §5 |
| **Design** | Persistência de melhorias ambientais e vínculo com moralidade | GDD §8 |
| **Design** | Regra exata de ativação de checkpoints | GDD §9 |
| **Design** | Limiar de moralidade, rotas mistas, leão em rota cruel, final duplo corrompido | GDD §10 |
| **Técnico** | Transformação segura: terreno some sob protagonista, colisões, objetos, inimigos | GDD §7 (crítico) |
| **Técnico** | Esfera de retorno: garantir acesso | GDD §7 |
| **Técnico** | Diferenciar transformação reversível vs. restauração permanente | GDD §7 |
| **Técnico** | Navegação inimigos: dinâmica vs. eventos manuais | GDD §5 |
| **Técnico** | Salvamento manual: persistência estado completo (cenário, inimigos, transformações, missões); incluir caderno/save animado, codex e notificações | GDD §9 |
| **Técnico** | Implementação (OpenSpec próprio): interações, `climb_box` com affordance sem conflito, saúde/dano/morte/cura, mochila, caderno/codex, captura e defesa por rota | D-038 a D-042 |
| **Técnico** | Normalização pastas para minúsculas (D-004) | D-004 |
| **Técnico** | Driver Linux / Vulkan validação | `02_TECHNICAL_ARCHITECTURE.md` |
| **Técnico** | Atualizar GUT 9.6.1 → 9.7.1 (suporte oficial a Godot 4.7–4.99; 9.6.1 valida só até 4.6.x e alerta no editor 4.8) | `02_TECHNICAL_ARCHITECTURE.md`, D-036 |
| **Arte/Técnico** | Avaliar contact shadows (Forward+) e demais recursos 4.8 (ver §8 de `02_TECHNICAL_ARCHITECTURE.md`) com validação visual/desempenho | `02_TECHNICAL_ARCHITECTURE.md` |
