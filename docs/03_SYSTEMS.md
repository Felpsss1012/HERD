# 03 — Sistemas (SYSTEMS)

> **Legenda de status:** `CONFIRMADO` · `PROPOSTO` · `PENDENTE` · `IMPLEMENTADO` · `PARCIAL` · `PENDENTE_IMPL`.
> Estado após TAREFA 007.3: **LOC-001 implementada e validada manualmente**; locomoção com **333 verificações nos validadores + 5 testes GUT (115 asserções)**. LOC-002 e sistemas avançados de gameplay continuam **não implementados**.

---

## 1. Sistemas Existentes no Projeto (Implementados)

| Sistema | Arquivo | Origem | Status |
|---|---|---|---|
| Controlador do protagonista (CharacterBody3D, 8 direções, estados IDLE/WALK/RUN/CROUCH/DODGE, sem salto) | `Scripts/player.gd` | TAREFA 002; corrida/agachamento/esquiva TAREFA 003 | `IMPLEMENTADO` |
| Apresentação visual em **oito direções** relativas à câmera, com espelhamento e histerese de 5° | `Scripts/player_visual.gd` | TAREFA 002 (4 dir) → TAREFA 003.1 (8 dir) | `IMPLEMENTADO` |
| Câmera inclinada com acompanhamento suave (única ativa) | `Scripts/follow_camera.gd` | TAREFA 002 | `IMPLEMENTADO` |
| Sprite 2D direcional em 3D (AnimatedSprite3D; 5 spritesheets idle, 4 frames) | `Scenes/Player.tscn` | Pré-existente; estendido TAREFA 002 | `IMPLEMENTADO` — protótipo |
| Cena de teste 3D (chão, sol, ambiente, player) | `Scenes/world_test.tscn` | Pré-existente | `IMPLEMENTADO` — preservada |
| Cadeia de inicialização + geometria de referência + paredes visíveis | `Scenes/core/main.tscn` | TAREFA 001; ampliado TAREFA 002 | `IMPLEMENTADO` |
| Mapa de input (`move_*`, `interact`, `sprint`, `crouch`, `dodge`) | `project.godot` | TAREFA 001; ampliado TAREFA 003 | `IMPLEMENTADO` |
| Painel de diagnóstico F3 (somente debug, somente leitura) | `Scripts/debug/debug_overlay.gd` | TAREFA 003.2 | `IMPLEMENTADO` |
| Arena de testes de locomoção (rampas, plataforma, borda de queda e F3) | `Scenes/debug/locomotion_test_arena.tscn` | TAREFA 007.2 | `IMPLEMENTADO` — infraestrutura de teste |
| Geometria reutilizável de rampa (malha e colisão côncava) | `Scripts/debug/ramp_geometry.gd` | TAREFA 007.2.2 | `IMPLEMENTADO` — infraestrutura de teste |
| Validação automatizada (fundação, protótipo, locomoção, rampas) | `tests/validate_*.gd` | TAREFAS 001/002/003/007.2.2 | `IMPLEMENTADO` |
| Testes comportamentais de integração (GUT 9.6.1) | `tests/gut/` | TAREFA 007.2.2 | `IMPLEMENTADO` |

---

## 1.1. Locomoção e Esquiva — Parâmetros Atuais

Valores do protótipo, sujeitos a balanceamento (`@export` em `Scripts/player.gd` / `Scenes/Player.tscn`):

| Parâmetro | Valor |
|---|---:|
| Caminhada (`move_speed`) | 4,0 u/s |
| Corrida (`move_speed × run_speed_multiplier`) | 6,8 u/s |
| Agachamento (`move_speed × crouch_speed_multiplier`) | 2,0 u/s |
| Distância nominal da esquiva | 3,0 unidades |
| Duração ativa da esquiva | 0,35 s |
| Recuperação | 0,20 s |
| Cooldown após fase ativa (inclui recuperação) | 1,5 s |
| Intervalo total entre esquivas | ≈ 1,85 s |

- Prioridade de estado: esquiva > agachamento > corrida > caminhada > idle.
- Movimento relativo ao plano horizontal da câmera; diagonais normalizadas por `Input.get_vector`.
- Sem salto; gravidade apenas mantém corpo no chão.
- Esquiva sem invulnerabilidade (LOC-003 preservado) e sem estado `RECOVERY` separado.
- Tentativas durante ativo/recuperação/cooldown ignoradas, não reiniciam timer, não entram em fila; segurar Espaço não dispara novas esquivas.
- **LOC-001** (esquiva somente no chão) está **IMPLEMENTADO** e validado automatizada e manualmente; tentativas no ar são rejeitadas sem efeitos colaterais.
- Caso H (Alternativa A): esquiva iniciada legitimamente no chão continua até o fim normal da fase ativa ao cruzar uma borda; a gravidade permanece ativa, recuperação/cooldown são preservados e novas esquivas ficam bloqueadas no ar.
- **LOC-002** (redução física de altura no agachamento) permanece **PENDENTE_IMPL**.
- Arena de testes: `Scenes/debug/locomotion_test_arena.tscn`, executável com F6; diagnóstico pelo painel F3.
- A geometria de rampas da arena (`Scripts/debug/ramp_geometry.gd`) é **infraestrutura de teste**, não padrão artístico ou arquitetural definitivo para os mapas do HERD.
- Regressão atual: 333/333 verificações nos quatro validadores + 5 testes GUT com 115 asserções.

---

## 2. Sistemas Previstos do Game Design (Não Implementados)

Os itens abaixo decorrem dos pilares confirmados em `docs/01_GAME_DESIGN.md`. Nenhum foi implementado; aguardam planejamento próprio e autorização via OpenSpec.

### 2.1. Exploração e Mundo

| Sistema | Pilar | Status | Observação |
|---|---|---|---|
| Navegação e descoberta de áreas | Exploração | `PENDENTE_IMPL` | Capítulos lineares sem retorno; transição por missões/arcanjos |
| Transição entre capítulos | Exploração | `PENDENTE_IMPL` | Aviso de missões perdíveis `PENDENTE` |
| Aldeias (NPCs, diálogos, comércio, missões, segredos) | Exploração | `PENDENTE_IMPL` | Ver `docs/09_SPRITE_CHECKLIST.md` NPCs |
| Missões secundárias (narrativas, não alteram julgamento) | Exploração | `PENDENTE_IMPL` | Podem ficar para trás |
| Progressão por mecânicas (sem XP/níveis) | Exploração | `PENDENTE_IMPL` | Design `PENDENTE` (GDD §3) |
| Inventário, moedas, itens de puzzle, colecionáveis | Exploração | `PENDENTE_IMPL` | Vida/cura `PENDENTE` |

### 2.2. Furtividade

| Sistema | Pilar | Status | Observação |
|---|---|---|---|
| Detecção por cones de visão | Furtividade | `PENDENTE_IMPL` | Ângulo, distância, obstáculos bloqueiam |
| Audição de passos/objetos | Furtividade | `PENDENTE_IMPL` | Raio de som, materiais afetam volume |
| Suspeita gradual + indicadores | Furtividade | `PENDENTE_IMPL` | UI: ícones suspeita/alerta/detecção |
| Comunicação de alertas entre inimigos | Furtividade | `PENDENTE_IMPL` | Propagação de estado |
| Patrulha, perseguição, fuga, re-esconder | Furtividade | `PENDENTE_IMPL` | Máquina de estados inimigo |
| Navegação dinâmica (rotas alternativas) | Furtividade | `PENDENTE_IMPL` | `PENDENTE` no GDD: dinâmico vs. manual |
| Objetos interativos destacados (aura/contorno) | Furtividade | `PENDENTE_IMPL` | Caixas móveis visualmente distintas |

### 2.3. Combate Ambiental

| Sistema | Pilar | Status | Observação |
|---|---|---|---|
| Arremessar pedras/objetos (distração) | Combate ambiental | `PENDENTE_IMPL` | Física + detecção inimigo |
| Derrubar árvores/estruturas | Combate ambiental | `PENDENTE_IMPL` | Destrutibilidade seletiva |
| Armadilhas ambientais | Combate ambiental | `PENDENTE_IMPL` | Espinhos, queda, fogo, empurrão |
| Manipular água/fogo/condições | Combate ambiental | `PENDENTE_IMPL` | Shaders + física |
| Empurrar inimigos para perigos | Combate ambiental | `PENDENTE_IMPL` | Interação física |
| Arcanjos multi-fase + armadilhas | Combate ambiental | `PENDENTE_IMPL` | Escolha matar/poupar no final |
| Anjos comuns (cruéis, alguns aliados secretos) | Combate ambiental | `PENDENTE_IMPL` | Poupáveis? `PENDENTE` |

### 2.4. Transformação Regional da Realidade

| Sistema | Pilar | Status | Observação |
|---|---|---|---|
| Esferas de transformação (descoberta, ativação) | Transformação | `PENDENTE_IMPL` | Uma região por esfera |
| Alternância ilimitada, reversível, sem custo | Transformação | `PENDENTE_IMPL` | Preserva posição do protagonista |
| Mudança: terreno, vegetação, obstáculos, caminhos | Transformação | `PENDENTE_IMPL` | Materials, meshes, navigation |
| Mudança: condições (água, vento, fogo), iluminação, som | Transformação | `PENDENTE_IMPL` | WorldEnvironment, audio |
| Inimigos adaptam rotas; alguns resistem | Transformação | `PENDENTE_IMPL` | Não decididos desaparecimento/substituição |
| Usos: puzzles, armadilhas, fugas, segredos, chefes, restauração | Transformação | `PENDENTE_IMPL` | Exemplos: floresta↔oceano, deserto↔floresta |
| **PENDENTE CRÍTICO**: terreno some sob protagonista, preservar colisões/objetos/inimigos, acesso à esfera retorno, diferenciar reversível vs. restauração permanente | Transformação | `PENDENTE_IMPL` | GDD §7 |

### 2.5. Restauração Ambiental

| Sistema | Pilar | Status |
|---|---|---|
| Plantar árvores, ajudar animais/ecossistemas | Meio ambiente | `PENDENTE_IMPL` |
| Resolver problemas ambientais nas aldeias | Meio ambiente | `PENDENTE_IMPL` |
| Consequências visuais no cenário (persistentes) | Meio ambiente | `PENDENTE_IMPL` |
| Vínculo com moralidade principal | Meio ambiente | `PENDENTE` |

### 2.6. Derrota, Checkpoint, Salvamento

| Sistema | Pilar | Status |
|---|---|---|
| Checkpoints específicos (entrada regiões, pós-chefes) | Progressão | `PENDENTE_IMPL` |
| Regra exata de ativação | Progressão | `PENDENTE` |
| Salvamento manual ≠ checkpoint (reaparece onde salvou) | Progressão | `PENDENTE_IMPL` |
| Persistência: cenário, inimigos, transformações, objetos, missões | Progressão | `PENDENTE_IMPL` |
| Segurança de locais de salvamento | Progressão | `PENDENTE` |

### 2.7. Moralidade e Desfechos

| Sistema | Pilar | Status |
|---|---|---|
| Escolhas matar/poupar arcanjos → consequências | Moralidade | `PENDENTE_IMPL` |
| Rota bondosa (Éden acolhedor) vs. cruel (eu corrompido) | Moralidade | `PENDENTE_IMPL` |
| Limiar de moralidade, rotas mistas | Moralidade | `PENDENTE` |
| Leão em rota cruel, final duplo corrompido | Moralidade | `PENDENTE` |
| Encontro com Deus (sobrevivência, não matar/poupar) | Moralidade | `PENDENTE_IMPL` |

### 2.8. Chefes e Arcanjos

| Sistema | Pilar | Status |
|---|---|---|
| Arcanjos principais (mín. 5: Miguel, Gabriel, Rafael + 2) | Chefes | `PENDENTE_IMPL` |
| Múltiplas fases com armadilhas ambientais | Chefes | `PENDENTE_IMPL` |
| Debilitados no chão → escolha matar/poupar | Chefes | `PENDENTE_IMPL` |
| Arcanjos secundários / minibosses | Chefes | `PENDENTE_IMPL` |
| Deus (encontro final, sobrevivência, vai embora) | Chefes | `PENDENTE_IMPL` |

### 2.9. Interação e Objetos

| Sistema | Pilar | Status |
|---|---|---|
| Empurrar / puxar / arrastar objetos | Interação | `PENDENTE_IMPL` |
| Carregar / arremessar objetos | Interação | `PENDENTE_IMPL` |
| Interagir / usar esfera / alavanca / botão | Interação | `PENDENTE_IMPL` |
| Coletar itens, abrir baús | Interação | `PENDENTE_IMPL` |
| Escalar / descer escadas | Interação | `PENDENTE_IMPL` |

### 2.10. Infraestrutura

| Sistema | Pilar | Status |
|---|---|---|
| Handoff dinâmico de câmera (`OverviewCamera`) | Infra | `PENDENTE_IMPL` |
| Ação `interact` (reservada, sem design) | Infra | `PROPOSTO` |
| Inventário, salvamento, IA de inimigos | Diversos | `PENDENTE_IMPL` |

---

## 3. Pendências Específicas de Locomoção (aprovadas)

| Item | Status | Observação |
|---|---|---|
| LOC-001 — esquiva somente no chão | `IMPLEMENTADO` | Validado automatizada e manualmente; Caso H Alternativa A; change OpenSpec arquivada |
| LOC-002 — agachamento reduz altura física (colisor) | `PENDENTE_IMPL` | Velocidade já implementada; via OpenSpec |
| LOC-003 — esquiva sem invulnerabilidade | `CONFIRMADO` | Nenhuma invulnerabilidade introduzida; preservado para combate |
| LOC-004 — cooldown anti-spam (1,5 s) | `IMPLEMENTADO` | Validado (TAREFA 003.2) |
| Refinar estado `DODGE` durante recuperação (avaliar `RECOVERY`) | `PENDENTE` | TAREFA 009 |
| Avaliar distância efetiva da esquiva (desaceleração prolonga deslocamento) | `PENDENTE` | TAREFA 010 |

---

## 4. Regras de Evolução

- Implementar apenas sistemas aprovados pelo criador (ver `04_ROADMAP.md` e `05_DECISIONS.md`).
- Seguir fluxo `AGENTS.md`: análise → implementação → validação.
- Alterações complexas passam por OpenSpec: `openspec-propose` → revisão → `openspec-apply-change` → validação → `openspec-archive-change`.
- Não confundir aprovação de Game Design com implementação.
- Preservar decisões LOC-001 a LOC-004 com seus estados atuais.

---

## 5. Referências

- `docs/01_GAME_DESIGN.md` — requisitos narrativos e mecânicos
- `docs/02_TECHNICAL_ARCHITECTURE.md` — arquitetura que suporta os sistemas
- `docs/04_ROADMAP.md` — tarefas de implementação
- `docs/05_DECISIONS.md` — decisões técnicas (D-XXX, LOC-XXX)
- `docs/06_PROGRESS.md` — histórico de validações
- `docs/08_ART_DIRECTION.md` — requisitos visuais dos sistemas
- `docs/09_SPRITE_CHECKLIST.md` — assets necessários por sistema
- `docs/10_TILESET_CHECKLIST.md` — ambientes necessários por sistema
- `openspec/specs/` — especificações formais vigentes (OpenSpec)
- `tests/validate_ramp_geometry.gd` — validador físico das rampas da arena
- `tests/gut/test_locomotion_arena.gd` — testes comportamentais de integração da arena
