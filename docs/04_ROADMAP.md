# 04 — Roadmap

> Atualizado em 26/12/2026.
> Status de tarefa: `FEITO` · `A_FAZER` · `BLOQUEADO` · `FUTURO`.
> `PROPOSTO` = sugestão técnica que precisa de aprovação do criador. `PENDENTE` = ainda sem definição.

## 1. LEIA PRIMEIRO (agente de IA)

**Objetivo atual:** criar o primeiro inimigo (anjo comum) com percepção e perseguição.
**Fila:** 010.0 → 010.1 → 010.2 → 010.3 → 010.4 → 010.5 → 010.6
**Modo:** executar várias tarefas em sequência.

### Regras de execução
1. Antes de começar: ler `AGENTS.md`, `docs/07_AI_HANDOFF.md` e rodar `git status --short`. Preservar alterações que já existirem.
2. OpenSpec: criar **uma** proposta para o bloco 010.1–010.6, incluindo os itens `PROPOSTO` da seção 3, e **esperar a aprovação do criador**. Depois de aprovada, seguir a fila sem pedir nova aprovação a cada tarefa.
3. Só avançar quando o "Pronto quando" da tarefa atual for cumprido e os testes anteriores continuarem passando.
4. Após cada tarefa: registrar o resultado em `docs/06_PROGRESS.md`.
5. Validação visual e manual não bloqueia a fila: anotar como pendente, sem declarar aprovada.

### Pare e pergunte se
- um teste falhar e a correção exigir sair do escopo;
- for preciso decidir algo de design que não esteja escrito;
- for preciso adicionar ou atualizar plugin, ou apagar/reorganizar arquivos;
- o estado do repositório contradisser este documento.

### Proibido
- Commit ou push sem autorização.
- Arte final por IA (usar formas simples como placeholder).
- Adicionar salto ou invulnerabilidade na esquiva.
- Modelo pago sem autorização.

### Testes (Godot 4.8)
Referência anterior: 333 verificações e 14 testes GUT (200 asserções). Os comandos estão em `docs/02_TECHNICAL_ARCHITECTURE.md`, seção 10.

---

## 2. Fila atual — Inimigos (tarefa 010)

### 010.0 — Sincronizar a documentação · `A_FAZER`
- **Depende de:** nada.
- **Fazer:** registrar a esquiva como concluída em `03_SYSTEMS.md` (seção 3), `06_PROGRESS.md` e `07_AI_HANDOFF.md`; preencher `12_PROJECT_STATE.md` com o estado verificado.
- **Não fazer:** alterar código; inventar resultados de teste.
- **Pronto quando:** nenhum desses arquivos listar a esquiva como pendente e o `12` não tiver `{{marcadores}}`.

### 010.1 — Base do inimigo · `A_FAZER`
- **Depende de:** 010.0 e proposta aprovada.
- **Fazer:** cena `Scenes/enemies/` com `CharacterBody3D` na camada 3 (`inimigos`), colisão, placeholder visual que mostre para onde olha e máquina de estados em `Scripts/enemies/`: PATRULHA, SUSPEITA, PERSEGUIÇÃO, BUSCA. Criar uma arena de teste própria.
- **Não fazer:** ataques, vida, arcanjos.
- **Pronto quando:** o inimigo aparece na arena, colide com o cenário e a troca de estados é testada.

### 010.2 — Patrulha e navegação · `A_FAZER`
- **Depende de:** 010.1.
- **Fazer:** patrulha entre pontos configuráveis, contornando obstáculos fixos.
- **Pronto quando:** completa o circuito várias vezes sem travar.

### 010.3 — Visão · `A_FAZER`
- **Depende de:** 010.2.
- **Fazer:** cone com ângulo e distância em `@export`; paredes bloqueiam a visão; considerar o jogador agachado. Ler a posição em `Player/CharacterBody3D` (D-016).
- **Pronto quando:** testes cobrem dentro do cone, fora do cone, longe demais e atrás de parede.

### 010.4 — Suspeita e indicador · `A_FAZER`
- **Depende de:** 010.3.
- **Fazer:** medidor que sobe ao ver o jogador e desce ao perder; ícone simples sobre a cabeça; estado no painel F3.
- **Pronto quando:** a detecção é gradual e os três casos (calmo, suspeito, alerta) são distinguíveis.

### 010.5 — Audição · `A_FAZER`
- **Depende de:** 010.4.
- **Fazer:** raio de ruído por movimento: corrida maior que caminhada, caminhada maior que agachado. Ao ouvir, o inimigo investiga o local.
- **Não fazer:** arremesso de objetos (fica na 009).
- **Pronto quando:** testes mostram alcances diferentes para os três movimentos.

### 010.6 — Perseguição, busca e captura · `A_FAZER`
- **Depende de:** 010.5.
- **Fazer:** perseguir o jogador detectado; ao perdê-lo, procurar na última posição e voltar à patrulha. Ao alcançar, reiniciar a arena de teste (provisório, não é o sistema de checkpoint).
- **Pronto quando:** dá para ser visto, fugir, se esconder atrás de parede e ver o inimigo voltar à patrulha.

---

## 3. Escolhas provisórias deste bloco (`PROPOSTO`)

- Navegação com malha estática (`NavigationRegion3D` + `NavigationAgent3D`). Navegação dinâmica continua `PENDENTE` (GDD §4).
- Valores de visão, audição, suspeita e velocidade são de teste, ajustáveis em `@export`.
- Um único inimigo por vez. Alerta entre inimigos fica para depois.

---

## 4. Depois desta fila (não iniciar sem autorização)

| ID | Tarefa | Status |
|---|---|---|
| 010.7 | Alertas entre inimigos, esconderijos e navegação dinâmica | `FUTURO` |
| 008 | Desempenho (30 FPS, GPU integrada), exportação Windows/Linux, validação Linux | `FUTURO` |
| 008.1 | Padronização artística e sprites do protagonista (arte humana) | `FUTURO` |
| 009 | Interação: empurrar, puxar, carregar, arremessar, subir em caixas (`climb_box` com affordance visível), alavancas, botões, esferas, coleta, esconderijos, captura e defesa por rota | `FUTURO` |
| 011 | Transformação regional reversível, preservando a posição (GDD §6) | `FUTURO` |
| 012 | Combate ambiental: distração, armadilhas, perigos, água/fogo, anjos atordoados/mortos por rota, defesa pacifista, arcanjos em fases | `FUTURO` |
| 013 | Checkpoints fixos, dano até a morte, retorno ao checkpoint ativado mais recente, cura com bandagens, salvamento em caderno (animação de save; salva a posição exata para reentrada, sem criar checkpoint) e persistência | `FUTURO` |
| 014 | Diálogos, matar/poupar, rotas bondosa e cruel, leão e duplo corrompido | `FUTURO` |
| 015 | Inventário (mochila), comércio, colecionáveis, progressão por mecânicas (sem XP) | `FUTURO` |
| 016 | Caderno/codex: capítulo atual "desenhado", descobertas por exploração e conversa, notificação no canto superior direito | `FUTURO` |

> Decisões aprovadas pelo criador em 26/12/2026 registradas em `05_DECISIONS.md` (D-038 a D-043; D-043 esclarece que o save manual não cria checkpoint: salva só a posição exata para reentrada, e o respawn pós-morte usa checkpoints específicos e fixos). Nada disso foi codificado; implementação exige OpenSpec próprio.

---

## 5. Fases de produção (`PROPOSTO`)

| Fase | Conteúdo | Depende de |
|---|---|---|
| A. Arte base | Sprites do protagonista, materiais base, paletas | 008.1 |
| B. Mundo | Biomas, modelos 3D modulares, mapas | A |
| C. Personagens | Leão, anjos, arcanjos, Deus, protagonista corrompido, NPCs | A |
| D. UI e VFX | HUD, menus, inventário, diálogos, retratos, efeitos | A |
| E. Integração | Montagem dos níveis e primeiro capítulo jogável (vertical slice) | A–D e sistemas 009–015 |
| F. Lançamento | Demais capítulos, otimização, exportação e validação | E |

Detalhes de assets: `08_ART_DIRECTION.md` a `11_COLOR_PALETTES.md`.

---

## 6. Concluído

| ID | Tarefa |
|---|---|
| 001 | Fundação do projeto |
| 002, 002.1 | Protótipo 2.5D e consolidação |
| 003, 003.1, 003.2 | Locomoção, 8 direções, correção de input, painel F3, cooldown |
| 004 | Documentação e Git (`1d13af8`) |
| 005 | OpenSpec (`07ce461`) |
| 006, 006.1, 006.2 | Ferramentas, configuração segura (D-029) e GDD v1.1 |
| 007.1–007.3 | LOC-001 (esquiva só no chão), arena, rampas e testes GUT |
| 007.5 | LOC-002 (agachamento físico) |
| — | Migração para Godot 4.8 (18/12/2026, D-035) |
| 007 | Ajustes de esquiva (`DODGE` e distância): dados como prontos pelo criador em 24/12/2026 |

---

## 7. Fora de escopo até nova ordem

- Multiplayer e IA além do descrito aqui.
- Novas dependências, plugins ou GDExtensions (já existentes: OpenCode, RTK, OpenSpec, GUT, Godot MCP).
- Roteador de modelos próprio.
- Reorganização de pastas.