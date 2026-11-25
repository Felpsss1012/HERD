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
| D-008 | Git local inicializado, `.gitignore` criado, **sem commits** | `PROPOSTO` | Exigência da TAREFA 001 (Etapa E). Primeiro commit depende de autorização. |
| D-009 | Importar o GDD v1.1 antes de qualquer decisão de game design | `PENDENTE` | Documento não está no repositório; decisão de não reconstruí-lo por suposição (instrução da TAREFA 001). |
| D-010 | Meta de 30 FPS como referência mínima de desempenho, **sem travar** o jogo em 30 FPS (`max_fps` não definido) | `CONFIRMADO` (TAREFA 002.1) | Travar o FPS mudaria a resposta de input/física sem necessidade. Reafirmado pela instrução da TAREFA 002.1. |
| D-011 | Trabalhar dentro do OneDrive (`Documentos\herd`) | `PENDENTE` | Sincronização do OneDrive pode travar/replicar o cache `.godot/`. Recomenda-se excluir `.godot/` da sincronização ou aceitar o risco. |
| D-012 | Representação visual provisória com `AnimatedSprite3D` (nó já existente em `Player.tscn`), sem billboard | `CONFIRMADO` (TAREFA 002) | `AnimatedSprite3D` suporta `SpriteFrames` com as 4 orientações e `pixel_size` para escala controlada sem deformação. Billboard completo foi descartado porque inclinaria o recorte artificialmente na câmera inclinada. |
| D-013 | Orientação visual em 4 direções por eixo dominante do movimento relativo à câmera; esquerda = `flip_h` do sprite direito | `CONFIRMADO` (TAREFA 002) | Não há spritesheet próprio para "esquerda"; espelhar preserva a arte existente. Os spritesheets diagonais (`down-right-idle`, `up-right-idle`) ficam reservados para refinamento futuro. |
| D-014 | Ambiente de teste ampliado em `Scenes/core/main.tscn` (paredes visíveis adicionadas às colisões existentes), preservando `world_test.tscn` | `CONFIRMADO` (TAREFA 002) | Menos arriscado que criar cena nova: mantém a cadeia de cenas da TAREFA 001 e permite verificar visualmente as colisões com paredes. |
| D-015 | Anomalia de transform do `Player/Camera3D` corrigida (transform identidade na cena + `follow_camera.gd` redefine posição/orientação globais a cada frame) | `CONFIRMADO` (TAREFA 002) | Corrige o achado da TAREFA 001 (eixo Z ≈ 59, matriz não ortogonal). A câmera original não foi removida; apenas normalizada e ganhou script de acompanhamento. |
| D-016 | `CharacterBody3D` é a posição canônica do protagonista; a raiz `Player` (`Node3D`) é apenas agrupador de instância (ponto de spawn) | `CONFIRMADO` (TAREFA 002.1) | `move_and_slide()` desloca somente o corpo, então a raiz fica para trás após o movimento — sistemas futuros que leiam a raiz obteriam posição obsoleta. Auditoria sem refatoração (nenhuma inconsistência atual comprovada: câmera, testes e visual já usam o corpo). |
| D-017 | `tests/_visual_probe_temp.gd` (e `.uid`) removido | `CONFIRMADO` (TAREFA 002.1) | Temporário por definição, sem dependentes de código e sem funcionalidade necessária (pressionar inputs automaticamente — o teste manual usa WASD). Remoção autorizada pela TAREFA 002.1. |

## Decisões que NÃO foram tomadas (por regra)

- Qualquer conteúdo de game design do GDD v1.1 (não importado — reconfirmado ausente na TAREFA 002).
- Gameplay avançado, assets externos, plugins, reorganização de arquivos pré-existentes.
- Salto, corrida, furtividade, combate, inventário, NPCs e transformação de realidade (fora do escopo da TAREFA 002).
- Commits/push sem autorização.
