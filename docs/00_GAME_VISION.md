# 00 — Visão do Jogo (GAME VISION)

> **Legenda de status:** `CONFIRMADO` — decisão aprovada pelo criador · `PROPOSTO` — recomendação técnica aguardando validação · `PENDENTE` — informação ainda não definida.
> Consolidação baseada no Game Design v1.1 (pacote de contextualização em `docs/01_GAME_DESIGN.md`).

---

## 1. Conceito — `CONFIRMADO`

**HERD** é um jogo de **fantasia sombria bíblica e pós-apocalíptica**, com terror religioso, melancolia e tema ambiental.
- Gênero: Exploração, furtividade, combate ambiental, transformação regional da realidade.
- Perspectiva: 3D inclinada (isométrica/oblíqua) com personagens 2D direcionais ("paper cutout").
- A humanidade devastou a Terra e negou Deus; soaram sete trombetas, anjos desceram para punir (não salvar).
- Anjos dominam aldeias e consomem humanos aos 30 anos.
- Protagonista: garoto em aldeia controlada; um leão que somente ele consegue ver o desperta; amigo o leva à aldeia; pais ajudam a fugir e são mortos; jornada pelos capítulos até o Éden.

---

## 2. Pilares de Gameplay — `CONFIRMADO`

| Pilar | Descrição |
|---|---|
| **Exploração** | Capítulos lineares sequenciais (sem retorno); aldeias com NPCs, missões, comércio, segredos; biomas variados (floresta, deserto, oceano, céu, ruínas). |
| **Furtividade** | Inimigos com visão por cones, audição, suspeita gradual, indicadores, comunicação de alertas; protagonista agacha, esconde, distrai, foge. |
| **Combate Ambiental** | Ênfase em uso do cenário: arremessar, derrubar, armadilhas, empurrar perigos, manipular água/fogo; não combate direto poderoso. Arcanjos em múltiplas fases com escolha matar/poupar. |
| **Transformação Regional** | Esferas alternam **uma região** (não o mundo); reversível, ilimitada, preserva posição; muda terreno, vegetação, obstáculos, iluminação, navegação, inimigos; puzzles, fugas, armadilhas, restauração. |

---

## 3. Direção Visual — `CONFIRMADO`

| Aspecto | Definição |
|---|---|
| **Cenários** | 3D estilizados/pixelados, estética diorama/maquete, pixel art detalhada (pixels menores) |
| **Personagens** | 2D pixel art como recortes de papel inseridos no 3D; 8 direções (5 desenhadas + 3 espelhadas para protagonista) |
| **Câmera** | Inclinada, acompanhamento suave, muda em áreas específicas; `OverviewCamera` reservada para áreas especiais |
| **Iluminação/Atmosfera** | Cinematográfica, shaders, cores por região; otimização para 30 FPS em GPU integrada |
| **Interface** | Medieval/religiosa; retratos, cinemáticas Godot, ilustrações especiais; caderno/codex do protagonista e notificação de nova descoberta no canto superior direito |
| **Arte final** | **Humana** (desenho manual, Blender, assets gratuitos licenciados); IA apenas referências/programação |

---

## 4. Plataformas e Desempenho — `CONFIRMADO`

- **Plataformas**: Windows e Linux
- **Meta**: 30 FPS estáveis em hardware modesto (i5 11ª gen, 8 GB RAM, GPU Intel integrada)
- **Renderizador**: Forward+ (`d3d12` Windows, Vulkan Linux); filtro Nearest; `max_fps` não definido (referência, não trava)

---

## 5. Narrativa, Mundo e Progressão — `CONFIRMADO` (resumo)

| Elemento | Status |
|---|---|
| **Premissa** | Humanidade negou Deus → 7 trombetas → anjos punem → dominação |
| **Protagonista** | Garoto, aldeia controlada, leão mental, fuga, jornada ao Éden |
| **Leão** | Visível apenas ao protagonista; fala e influencia decisões; natureza verdadeira indefinida; confronto na rota bondosa |
| **Estrutura** | Capítulos lineares sequenciais; cada um com aldeia(s), NPCs, **1 arcanjo principal** |
| **Arcanjos** | Mínimo 5 desejados (Miguel, Gabriel, Rafael + 2); lista definitiva `PENDENTE` |
| **Escolhas** | Matar/poupar arcanjos → consequências no final, leão, dificuldade, estado ambiental |
| **Restauração** | Pequenas ações (plantar, ajudar ecossistemas) → consequências visuais no cenário |
| **Derrota** | Sofre dano até a morte; volta ao checkpoint ativado mais recente (pontos específicos e fixos do cenário); causas: ataques de anjos, NPCs maldosos, animais etc. |
| **Caderno e descobertas** | Capítulo atual "desenhado", animação de save (salva a posição exata para reentrada; não cria checkpoint — D-043), codex de anjos/NPCs etc. liberado por exploração e conversa; notificação no canto superior direito ao descobrir algo novo |
| **Cura e mochila** | Cura com bandagens etc.; mochila para guardar itens |
| **Desfecho** | Todos enfrentam Deus (sobrevivência, não matar/poupar); rota bondosa = Éden acolhedor; rota cruel = confronto com eu corrompido + **outro final não definido** |

---

## 6. Sistemas Principais (visão geral)

| Sistema | Estado |
|---|---|
| Locomoção 8 direções (caminhada, corrida, agachamento, esquiva) | `CONFIRMADO` — **implementado e validado** (TAREFAS 002–003.2) |
| Ausência de pulo | `CONFIRMADO` |
| Interação ambiental (empurrar, puxar, carregar, arremessar, subir em caixas) | `CONFIRMADO` — **pendente implementação** (climb_box aprovado, D-042; affordance visível sem conflitar com fuga/desafios) |
| Furtividade (visão, som, suspeita, perseguição, captura por rota) | `CONFIRMADO` — **pendente implementação** (pacifista empurra e foge; genocida mata — D-039) |
| Combate ambiental (distração, armadilhas, manipulação, anjos atordoados/mortos por rota) | `CONFIRMADO` — **pendente implementação** (anjos básicos com patrulhas definidas — D-038; defesa pacifista — D-039) |
| Transformação regional por esferas (reversível, preserva posição) | `CONFIRMADO` — **pendente implementação** |
| Puzzles ambientais e restauração | `CONFIRMADO` — **pendente implementação** |
| Aldeias, NPCs, missões secundárias, comércio | `CONFIRMADO` — **pendente implementação** |
| Inventário (mochila), cura (bandagens etc.), progressão por mecânicas (sem XP/níveis tradicionais) | `CONFIRMADO` — **pendente implementação** (D-041) |
| Checkpoints, dano/morte/respawn, salvamento em caderno (animação de save), codex com notificações | `CONFIRMADO` — **pendente implementação** (D-040/D-041) |
| Moralidade (matar/poupar arcanjos, rota bondosa/cruel) | `CONFIRMADO` — **pendente implementação** |
| Chefes (arcanjos multi-fase, Deus encontro final) | `CONFIRMADO` — **pendente implementação** |

---

## 7. Riscos e Ambiguidades Prioritárias — `CONFIRMADO` (do GDD v1.1)

1. **Escopo muito grande** para desenvolvimento individual → recomenda *vertical slice* antes de produção em escala
2. Regras de sprite direcional vs. câmera/billboard, resolução, consistência visual
3. Transformação segura de terreno, física, navegação, persistência, esfera de retorno
4. Salvamento manual exato vs. checkpoint, estado de mundo ao morrer/recarregar (relação save × checkpoint resolvida em D-043, 26/12/2026: save manual não cria checkpoint; respawn usa checkpoints fixos)
5. XP/níveis (provavelmente não), vida/cura, habilidades, curva de progressão
6. Missões secundárias perdíveis e aviso antes de avançar capítulo
7. Rotas morais, leão em rota cruel, final do duplo corrompido, consequências de poupar arcanjos
8. Quantos capítulos e quais arcanjos; critérios de término e progressão
9. Orçamento de performance realista e testes Windows/Linux em GPU integrada
10. Licenças de assets e pipeline de produção artística humana

---

## 8. Próximos Passos Imediatos

- **TAREFA 006.2**: Consolidação integral do Game Design v1.1 (este documento)
- **TAREFA 007/008**: LOC-001 e LOC-002 via OpenSpec (conclusão da locomoção)
- **TAREFA 008.1**: Padronização artística e integração dos sprites do protagonista
- **TAREFA 009–010**: Refinar estado DODGE e avaliar distância efetiva da esquiva
- **TAREFA 011–013**: Desempenho gráfico, exportação Windows/Linux, validação Linux

---

## 9. Referências entre Documentos

| Documento | Conteúdo |
|---|---|
| `docs/01_GAME_DESIGN.md` | Narrativa completa, mecânicas detalhadas, decisões confirmadas/pendentes |
| `docs/02_TECHNICAL_ARCHITECTURE.md` | Engine, renderização, física, cenas, input, performance, testes |
| `docs/03_SYSTEMS.md` | Catálogo de sistemas implementados e previstos com estados |
| `docs/04_ROADMAP.md` | Tarefas concluídas, próximas candidatas, fora de escopo |
| `docs/05_DECISIONS.md` | Registro de decisões técnicas e de design com IDs e status |
| `docs/06_PROGRESS.md` | Histórico detalhado de tarefas, validações, estado do Git |
| `docs/07_AI_HANDOFF.md` | Estado compacto para próxima sessão |
| `docs/08_ART_DIRECTION.md` | Direção visual, regras de produção, parâmetros pendentes |
| `docs/09_SPRITE_CHECKLIST.md` | Checklist detalhado de sprites por personagem/tipo |
| `docs/10_TILESET_CHECKLIST.md` | Checklist de tilesets, materiais, meshes 3D, biomas, mapas |
| `docs/11_COLOR_PALETTES.md` | Paletas de cores por bioma/tema (sugestões iniciais) |
| `docs/12_PROJECT_STATE.md` | Status do projeto atualmente |
| `docs/13_SESSION_PROTOCOL.md` | Norma permanente de execução e continuidade entre sessões e agentes de IA. |
