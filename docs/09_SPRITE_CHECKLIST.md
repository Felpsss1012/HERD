# 09 — Checklist de Sprites (SPRITE CHECKLIST)

> Status de produção agora fica em `docs/art/SPRITE_CHECKLIST.md`. Este arquivo guarda o escopo.

> **Legenda de status:** `CONFIRMADO` — requisito aprovado · `CANDIDATO` — sugestão do checklist artístico, depende de confirmação · `DEPENDENTE` — aguarda decisão futura (ex.: design de inimigo, roteiro).
> **Fonte:** `sprites.md` (raiz do projeto) — checklist mestre de planejamento visual inicial.
> **Convenção:** [ ] = pendente; [x] = produzido/importado/integrado/validado.
> **Protagonista:** 5 direções desenhadas (Up, Up-Right, Right, Down-Right, Down) + 3 espelhadas (Up-Left, Left, Down-Left). **Outros personagens: espelhamento `PENDENTE`** (designs assimétricos).

---

## 1. Protagonista

### 1.1. Base (5 direções desenhadas + 3 espelhadas)
| Asset | Status | Tipo | Observação |
|---|---|---|---|
| Sprite base frontal (Down) | [ ] | Produção |  |
| Sprite base costas (Up) | [ ] | Produção |  |
| Sprite base lateral (Right) | [ ] | Produção | Left = espelhado |
| Sprite base diagonal superior (Up-Right) | [ ] | Produção | Up-Left = espelhado |
| Sprite base diagonal inferior (Down-Right) | [ ] | Produção | Down-Left = espelhado |

> **Nota:** Os 5 sprites *idle* existentes em `Assets/player/` são **protótipos**, não arte final.

### 1.2. Idle (8 direções)
| Asset | Status | Tipo |
|---|---|---|
| Idle Up | [ ] | Produção |
| Idle Up-Right | [ ] | Produção |
| Idle Right | [ ] | Produção |
| Idle Down-Right | [ ] | Produção |
| Idle Down | [ ] | Produção |
| Idle Up-Left (espelhado) | [ ] | Integração |
| Idle Left (espelhado) | [ ] | Integração |
| Idle Down-Left (espelhado) | [ ] | Integração |

### 1.3. Caminhada (Walk — 8 direções)
| Asset | Status | Tipo |
|---|---|---|
| Walk Up | [ ] | Produção |
| Walk Up-Right | [ ] | Produção |
| Walk Right | [ ] | Produção |
| Walk Down-Right | [ ] | Produção |
| Walk Down | [ ] | Produção |
| Walk Up-Left (espelhado) | [ ] | Integração |
| Walk Left (espelhado) | [ ] | Integração |
| Walk Down-Left (espelhado) | [ ] | Integração |

### 1.4. Corrida (Run — 8 direções)
| Asset | Status | Tipo |
|---|---|---|
| Run Up | [ ] | Produção |
| Run Up-Right | [ ] | Produção |
| Run Right | [ ] | Produção |
| Run Down-Right | [ ] | Produção |
| Run Down | [ ] | Produção |
| Run Up-Left (espelhado) | [ ] | Integração |
| Run Left (espelhado) | [ ] | Integração |
| Run Down-Left (espelhado) | [ ] | Integração |

### 1.5. Agachado / Furtividade (Crouch — 6 direções mínimas)
| Asset | Status | Tipo |
|---|---|---|
| Crouch Idle Up | [ ] | Produção |
| Crouch Idle Up-Right | [ ] | Produção |
| Crouch Idle Right | [ ] | Produção |
| Crouch Idle Down-Right | [ ] | Produção |
| Crouch Idle Down | [ ] | Produção |
| Crouch Walk Up | [ ] | Produção |
| Crouch Walk Up-Right | [ ] | Produção |
| Crouch Walk Right | [ ] | Produção |
| Crouch Walk Down-Right | [ ] | Produção |
| Crouch Walk Down | [ ] | Produção |

> Direções esquerdas: `PENDENTE` — avaliar se usa espelhamento ou sprites dedicados.

### 1.6. Esquiva (Dodge — 8 direções)
| Asset | Status | Tipo |
|---|---|---|
| Dodge Up | [ ] | Produção |
| Dodge Up-Right | [ ] | Produção |
| Dodge Right | [ ] | Produção |
| Dodge Down-Right | [ ] | Produção |
| Dodge Down | [ ] | Produção |
| Dodge Up-Left (espelhado) | [ ] | Integração |
| Dodge Left (espelhado) | [ ] | Integração |
| Dodge Down-Left (espelhado) | [ ] | Integração |

### 1.7. Interações (direção principal + variações conforme necessidade)
| Asset | Status | Tipo | Classificação |
|---|---|---|---|
| Empurrar objeto | [ ] | Produção | Obrigatório confirmado |
| Puxar objeto | [ ] | Produção | Obrigatório confirmado |
| Carregar objeto | [ ] | Produção | Obrigatório confirmado |
| Arremessar objeto | [ ] | Produção | Obrigatório confirmado |
| Interagir / usar esfera | [ ] | Produção | Obrigatório confirmado |
| Interagir / alavanca / botão | [ ] | Produção | Obrigatório confirmado |
| Coletar item | [ ] | Produção | Obrigatório confirmado |
| Abrir baú / recipiente | [ ] | Produção | Candidato |
| Escalar escada | [ ] | Produção | Candidato |
| Descer escada | [ ] | Produção | Candidato |
| Subir em caixa (`climb_box`) | [ ] | Produção | Obrigatório confirmado (D-042) |
| Empurrar inimigo (`shove`) | [ ] | Produção | Obrigatório confirmado (D-039) |
| Defesa / aparar (`defend`) | [ ] | Produção | Obrigatório confirmado (D-039, rota pacifista) |
| Contra-ataque curto (`counter`) | [ ] | Produção | Obrigatório confirmado (D-039, rota pacifista) |
| Atordoar (`stun`) | [ ] | Produção | Obrigatório confirmado (D-038) |
| Golpe de faca / matar (`attack_knife`) | [ ] | Produção | Obrigatório confirmado (D-038/D-039, rota genocida) |
| Agarrar-se / debater-se (`grabbed` / `struggle`) | [ ] | Produção | Obrigatório confirmado (D-039, captura) |
| Abrir/desenhar no caderno (`use_notebook`, save) | [ ] | Produção | Obrigatório confirmado (D-040) |
| Aplicar bandagem / curar (`use_bandage`) | [ ] | Produção | Obrigatório confirmado (D-041) |

### 1.8. Estados de Impacto
| Asset | Status | Tipo | Classificação |
|---|---|---|---|
| Hurt frontal | [ ] | Produção | Obrigatório confirmado |
| Hurt costas | [ ] | Produção | Obrigatório confirmado |
| Hurt lateral | [ ] | Produção | Obrigatório confirmado |
| Queda / derrubado | [ ] | Produção | Obrigatório confirmado |
| Levantar | [ ] | Produção | Obrigatório confirmado |
| Morte | [ ] | Produção | Obrigatório confirmado |
| Respawn / retorno de checkpoint | [ ] | Produção | Obrigatório confirmado |

### 1.9. Estados Narrativos
| Asset | Status | Tipo | Classificação |
|---|---|---|---|
| Rezar / contemplar | [ ] | Produção | Candidato |
| Fadiga / exaustão | [ ] | Produção | Candidato |
| Segurar faca / arma narrativa | [ ] | Produção | Obrigatório confirmado (cena final) |
| Cutscene neutra | [ ] | Produção | Candidato |
| Cutscene tristeza / luto | [ ] | Produção | Candidato |

---

## 2. Leão

> Existe apenas na mente do protagonista. Design realista (não caricato). Espelhamento `PENDENTE`.

| Asset | Status | Tipo | Classificação |
|---|---|---|---|
| Idle | [ ] | Produção | Obrigatório confirmado |
| Andar | [ ] | Produção | Obrigatório confirmado |
| Sentado | [ ] | Produção | Obrigatório confirmado |
| Observando | [ ] | Produção | Candidato |
| Rosnar | [ ] | Produção | Candidato |
| Falar 1 | [ ] | Produção | Obrigatório confirmado |
| Falar 2 | [ ] | Produção | Candidato |
| Falar 3 | [ ] | Produção | Candidato |
| Aparição / materialização | [ ] | Produção | Candidato |
| Desaparecimento | [ ] | Produção | Candidato |
| Expressão manipuladora | [ ] | Produção | Candidato |
| Expressão agressiva | [ ] | Produção | Candidato |
| Expressão "calma" | [ ] | Produção | Candidato |
| Postura de confronto | [ ] | Produção | Candidato |
| Animação para luta final (rota bondosa) | [ ] | Produção | Dependente (roteiro) |

---

## 3. Anjos Comuns

> Design base + variações. Espelhamento `PENDENTE` (asas/armaduras assimétricas).

### 3.1. Base Padrão (6 direções mínimas)
| Asset | Status | Tipo |
|---|---|---|
| Idle Up | [ ] | Produção |
| Idle Up-Right | [ ] | Produção |
| Idle Right | [ ] | Produção |
| Idle Down-Right | [ ] | Produção |
| Idle Down | [ ] | Produção |
| Walk Up | [ ] | Produção |
| Walk Up-Right | [ ] | Produção |
| Walk Right | [ ] | Produção |
| Walk Down-Right | [ ] | Produção |
| Walk Down | [ ] | Produção |
| Patrulha / alerta | [ ] | Produção |
| Suspeita | [ ] | Produção |
| Detecção | [ ] | Produção |
| Perseguição | [ ] | Produção |
| Ataque 1 | [ ] | Produção |
| Ataque 2 | [ ] | Produção |
| Hurt | [ ] | Produção |
| Morte / queda | [ ] | Produção |
| Asa aberta | [ ] | Produção |
| Asa fechada | [ ] | Produção |
| Atordoado (`stunned`) | [ ] | Produção |
| Agarrar / capturar (`grab`) | [ ] | Produção |

### 3.2. Variações (cada uma com conjunto reduzido)
| Variação | Status | Classificação |
|---|---|---|
| Anjo soldado | [ ] | Candidato |
| Anjo vigia | [ ] | Candidato |
| Anjo executor | [ ] | Candidato |
| Anjo corrompido | [ ] | Candidato |
| Anjo aliado secreto aos humanos | [ ] | Dependente (roteiro) |

---

## 4. Arcanjos / Chefes

> **Pelo menos 5 arcanjos principais desejados** (Miguel, Gabriel, Rafael confirmados como desejados; lista definitiva `PENDENTE`). Cada arcanjo tem estrutura própria.

### 4.1. Estrutura por Arcanjo (repetir para cada)
| Asset | Status | Tipo | Classificação |
|---|---|---|---|
| Concept sprite base | [ ] | Produção | Obrigatório confirmado |
| Idle | [ ] | Produção | Obrigatório confirmado |
| Movimento | [ ] | Produção | Obrigatório confirmado |
| Ataque fase 1 | [ ] | Produção | Obrigatório confirmado |
| Ataque fase 2 | [ ] | Produção | Obrigatório confirmado |
| Ataque especial | [ ] | Produção | Obrigatório confirmado |
| Hurt | [ ] | Produção | Obrigatório confirmado |
| Debilitado no chão | [ ] | Produção | Obrigatório confirmado (escolha misericórdia/execução) |
| Pose de misericórdia | [ ] | Produção | Obrigatório confirmado |
| Pose de execução | [ ] | Produção | Obrigatório confirmado |
| Transformação / transição de fase | [ ] | Produção | Obrigatório confirmado |
| Retrato de diálogo | [ ] | Produção | Obrigatório confirmado |
| Efeito visual próprio | [ ] | Produção | Candidato |

### 4.2. Arcanjos Específicos (nomes desejados, não confirmados como finais)
| Arcanjo | Status | Observação |
|---|---|---|
| Miguel | [ ] | Desejado pelo criador |
| Gabriel | [ ] | Desejado pelo criador |
| Rafael | [ ] | Desejado pelo criador |
| Arcanjo 04 | [ ] | Pendente definição |
| Arcanjo 05 | [ ] | Pendente definição |

---

## 5. Deus / Encontro Final

| Asset | Status | Tipo | Classificação |
|---|---|---|---|
| Forma base | [ ] | Produção | Obrigatório confirmado |
| Forma de combate | [ ] | Produção | Obrigatório confirmado |
| Canalização de ataque | [ ] | Produção | Obrigatório confirmado |
| Ataque 1 | [ ] | Produção | Obrigatório confirmado |
| Ataque 2 | [ ] | Produção | Obrigatório confirmado |
| Ataque de área | [ ] | Produção | Obrigatório confirmado |
| Ataque celestial | [ ] | Produção | Obrigatório confirmado |
| Interrupção do combate | [ ] | Produção | Obrigatório confirmado (Deus para e vai embora) |
| Pose de fala | [ ] | Produção | Obrigatório confirmado |
| Retrato / ícone de diálogo | [ ] | Produção | Obrigatório confirmado |
| Efeitos de luz sagrada | [ ] | Produção | Candidato |
| Efeito de impacto divino | [ ] | Produção | Candidato |

---

## 6. Protagonista Corrompido (Rota Cruel)

> Enfrentado após luta final na rota cruel. **Outro final depois dessa luta não definido** — não inventar.

| Asset | Status | Tipo | Classificação |
|---|---|---|---|
| Idle | [ ] | Produção | Obrigatório confirmado |
| Walk | [ ] | Produção | Obrigatório confirmado |
| Run | [ ] | Produção | Obrigatório confirmado |
| Ataque 1 | [ ] | Produção | Obrigatório confirmado |
| Ataque 2 | [ ] | Produção | Obrigatório confirmado |
| Hurt | [ ] | Produção | Obrigatório confirmado |
| Forma corrompida especial | [ ] | Produção | Candidato |
| Morte / dissipação | [ ] | Produção | Obrigatório confirmado |
| Retrato de diálogo / confronto | [ ] | Produção | Obrigatório confirmado |

---

## 7. NPCs Humanos

### 7.1. Tipos Básicos (cada um com animações mínimas)
| NPC | Status | Classificação |
|---|---|---|
| Pai | [ ] | Obrigatório confirmado |
| Mãe | [ ] | Obrigatório confirmado |
| Amigo do início | [ ] | Obrigatório confirmado |
| Criança aldeã | [ ] | Candidato |
| Aldeão homem | [ ] | Candidato |
| Aldeã mulher | [ ] | Candidato |
| Ancião / líder | [ ] | Candidato |
| Comerciante | [ ] | Candidato |
| Ferido / doente | [ ] | Candidato |
| Sobrevivente fugitivo | [ ] | Candidato |
| Humano hostil | [ ] | Candidato |
| Humano religioso / devoto | [ ] | Candidato |
| Falso líder / antagonista secundário | [ ] | Dependente (roteiro) |

### 7.2. Animações Mínimas por NPC Importante
| Animação | Status |
|---|---|
| Idle | [ ] |
| Walk | [ ] |
| Falar | [ ] |
| Reação emocional | [ ] |
| Sentado (quando necessário) | [ ] |
| Hurt / queda (quando necessário) | [ ] |

### 7.3. Retratos de Diálogo
| Retrato | Status | Classificação |
|---|---|---|
| Protagonista | [ ] | Obrigatório confirmado |
| Pai | [ ] | Obrigatório confirmado |
| Mãe | [ ] | Obrigatório confirmado |
| Amigo | [ ] | Obrigatório confirmado |
| Leão | [ ] | Obrigatório confirmado |
| Aldeão genérico | [ ] | Candidato |
| Comerciante | [ ] | Candidato |
| Arcanjos (cada um) | [ ] | Obrigatório confirmado |
| Deus | [ ] | Obrigatório confirmado |
| Protagonista corrompido | [ ] | Obrigatório confirmado |

---

## 8. Outros Inimigos / Mini-Chefes

> **Não constituem requisitos aprovados automaticamente** — sugestões do checklist artístico.

### 8.1. Mini-Chefes
| Asset | Status | Classificação |
|---|---|---|
| Mini-chefe 01 | [ ] | Candidato |
| Mini-chefe 02 | [ ] | Candidato |
| Mini-chefe 03 | [ ] | Candidato |
| Mini-chefe 04 | [ ] | Candidato |
| Mini-chefe 05 | [ ] | Candidato |

### 8.2. Fauna / Criaturas do Ambiente
| Asset | Status | Classificação |
|---|---|---|
| Lobo / fera | [ ] | Candidato |
| Corvo / ave | [ ] | Candidato |
| Animal restaurado | [ ] | Candidato |
| Criatura corrompida | [ ] | Candidato |
| Inseto / praga | [ ] | Candidato |
| Peixe / criatura aquática | [ ] | Candidato |
| Ser aéreo / vigilante | [ ] | Candidato |

---

## 9. Itens e Objetos Coletáveis

### 9.1. Coletáveis Gerais
| Asset | Status | Classificação |
|---|---|---|
| Moeda | [ ] | Candidato |
| Fragmento sagrado | [ ] | Candidato |
| Chave | [ ] | Candidato |
| Documento | [ ] | Candidato |
| Pergaminho | [ ] | Candidato |
| Livro | [ ] | Candidato |
| Carta | [ ] | Candidato |
| Relíquia | [ ] | Candidato |
| Item de missão | [ ] | Candidato |
| Colecionável narrativo | [ ] | Candidato |

### 9.2. Cura / Suporte
| Asset | Status | Classificação |
|---|---|---|
| Erva | [ ] | Candidato |
| Fruto | [ ] | Candidato |
| Água | [ ] | Candidato |
| Bandagem | [ ] | Obrigatório confirmado (D-041) |
| Refeição simples | [ ] | Candidato |

### 9.3. Equipamentos / Utilitários
| Asset | Status | Classificação |
|---|---|---|
| Faca | [ ] | Obrigatório confirmado (narrativa) |
| Lanterna / tocha | [ ] | Candidato |
| Ferramenta simples | [ ] | Candidato |
| Objeto de puzzle | [ ] | Obrigatório confirmado |
| Símbolo / amuleto | [ ] | Candidato |

---

## 10. Objetos Interativos de Gameplay

> Necessários para: empurrar, puxar, carregar, arremessar, puzzles, furtividade, transformação.

| Asset | Status | Classificação |
|---|---|---|
| Caixa pequena | [ ] | Obrigatório confirmado |
| Caixa média | [ ] | Obrigatório confirmado |
| Caixa grande | [ ] | Obrigatório confirmado |
| Barril | [ ] | Candidato |
| Pedra arremessável | [ ] | Obrigatório confirmado |
| Tronco arrastável | [ ] | Candidato |
| Coluna derrubável | [ ] | Candidato |
| Ponte quebrada / reparável | [ ] | Candidato |
| Porta simples | [ ] | Candidato |
| Portão | [ ] | Candidato |
| Alavanca | [ ] | Obrigatório confirmado |
| Botão de pressão | [ ] | Candidato |
| Corrente / mecanismo | [ ] | Candidato |
| **Esfera de transformação** | [ ] | **Obrigatório confirmado** |
| Checkpoint | [ ] | Obrigatório confirmado |
| Baú | [ ] | Candidato |
| Mesa / bancada interativa | [ ] | Candidato |
| Armadilha de espinhos | [ ] | Candidato |
| Armadilha de queda | [ ] | Candidato |
| Armadilha de fogo | [ ] | Candidato |
| Armadilha de empurrão | [ ] | Candidato |
| Ponto de esconderijo | [ ] | Obrigatório confirmado (furtividade) |
| Arbusto para esconder | [ ] | Obrigatório confirmado |
| Armário / estrutura de esconderijo | [ ] | Candidato |
| Escada | [ ] | Candidato |
| Elevador / plataforma | [ ] | Candidato |
| Cristal / foco de energia | [ ] | Candidato |
| Totem / altar | [ ] | Candidato |

---

## 11. Efeitos Visuais (VFX em Sprite)

### 11.1. Protagonista
| Asset | Status | Classificação |
|---|---|---|
| Poeira de passo | [ ] | Candidato |
| Rastro de corrida | [ ] | Candidato |
| Rastro de esquiva | [ ] | Candidato |
| Impacto de dano | [ ] | Candidato |
| Interação com item | [ ] | Candidato |
| Brilho de checkpoint | [ ] | Candidato |

### 11.2. Furtividade
| Asset | Status | Classificação |
|---|---|---|
| Ícone de suspeita | [ ] | Obrigatório confirmado |
| Ícone de alerta | [ ] | Obrigatório confirmado |
| Ícone de detecção | [ ] | Obrigatório confirmado |
| Indicador de som | [ ] | Candidato |
| Indicador de esconderijo | [ ] | Candidato |

### 11.3. Transformação Regional
| Asset | Status | Classificação |
|---|---|---|
| Ativação da esfera | [ ] | Obrigatório confirmado |
| Transição de ambiente | [ ] | Obrigatório confirmado |
| Brilho de troca | [ ] | Candidato |
| Partículas de restauração | [ ] | Candidato |
| Partículas de corrupção | [ ] | Candidato |
| Distorção visual | [ ] | Candidato |

### 11.4. Combate Ambiental
| Asset | Status | Classificação |
|---|---|---|
| Explosão pequena | [ ] | Candidato |
| Queda de objeto | [ ] | Candidato |
| Quebra de madeira | [ ] | Candidato |
| Quebra de pedra | [ ] | Candidato |
| Fogo | [ ] | Candidato |
| Água espirrando | [ ] | Candidato |
| Espinhos surgindo | [ ] | Candidato |

### 11.5. Anjos / Sagrado
| Asset | Status | Classificação |
|---|---|---|
| Brilho angelical | [ ] | Candidato |
| Golpe sagrado | [ ] | Candidato |
| Asas / pena | [ ] | Candidato |
| Luz de julgamento | [ ] | Candidato |
| Runa divina | [ ] | Candidato |

### 11.6. Sombrios / Corrupção
| Asset | Status | Classificação |
|---|---|---|
| Fumaça escura | [ ] | Candidato |
| Energia corrupta | [ ] | Candidato |
| Sangue estilizado | [ ] | Candidato |
| Dissolução | [ ] | Candidato |
| Rachadura sombria | [ ] | Candidato |

---

## 12. Interface (UI) — Sprites / Elementos 2D

### 12.1. HUD
| Asset | Status | Classificação |
|---|---|---|
| Barra de vida | [ ] | Obrigatório confirmado (D-041) |
| Ícone de vida | [ ] | Candidato |
| Ícone de item | [ ] | Candidato |
| Ícone de moeda / recurso | [ ] | Candidato |
| Ícone de cooldown de esquiva | [ ] | Obrigatório confirmado |
| Indicador de checkpoint | [ ] | Candidato |
| Indicador de interação | [ ] | Candidato |
| Indicador de furtividade | [ ] | Obrigatório confirmado |

### 12.2. Menus
| Asset | Status | Classificação |
|---|---|---|
| Moldura de botão | [ ] | Candidato |
| Painel de menu | [ ] | Candidato |
| Cursor / seleção | [ ] | Candidato |
| Ícone salvar | [ ] | Candidato |
| Ícone carregar | [ ] | Candidato |
| Ícone configurações | [ ] | Candidato |
| Ícone sair | [ ] | Candidato |

### 12.3. Inventário / Loja
| Asset | Status | Classificação |
|---|---|---|
| Slot vazio | [ ] | Candidato |
| Slot selecionado | [ ] | Candidato |
| Fundo de item | [ ] | Candidato |
| Ícones de categorias | [ ] | Candidato |
| Moldura de tooltip | [ ] | Candidato |

### 12.4. Diálogos
| Asset | Status | Classificação |
|---|---|---|
| Caixa de diálogo | [ ] | Obrigatório confirmado |
| Ponteiro / seta | [ ] | Candidato |
| Moldura de retrato | [ ] | Obrigatório confirmado |
| Balão especial do leão | [ ] | Candidato |
| Balão especial divino | [ ] | Candidato |

### 12.5. Caderno, Codex, Notificações e Mochila (26/12/2026)
| Asset | Status | Classificação |
|---|---|---|
| Capa/página do caderno do protagonista | [ ] | Obrigatório confirmado (D-040) |
| Página do capítulo atual "desenhado" | [ ] | Obrigatório confirmado (D-040) |
| Animação de salvamento (caderno/desenho) | [ ] | Obrigatório confirmado (D-040) |
| Aba/lista de anjos descobertos | [ ] | Obrigatório confirmado (D-040) |
| Aba/lista de NPCs descobertos | [ ] | Obrigatório confirmado (D-040) |
| Entrada bloqueada / não descoberta | [ ] | Obrigatório confirmado (D-040) |
| Notificação de nova descoberta (canto superior direito) | [ ] | Obrigatório confirmado (D-040) |
| Tela/ícone de mochila (inventário) | [ ] | Obrigatório confirmado (D-041) |
| Ícone de bandagem / item de cura | [ ] | Obrigatório confirmado (D-041) |
| Indicador de affordance de subir/puxar caixa | [ ] | Obrigatório confirmado (D-042) |

---

## 13. Resumo por Classificação

| Classificação | Contagem Aproximada | Observação |
|---|---|---|
| **Obrigatório confirmado** | ~85 | Requisitos do GDD v1.1 confirmados |
| **Candidato / sugestão** | ~180 | Do checklist artístico, aguardam confirmação |
| **Dependente de decisão futura** | ~15 | Aguardam roteiro, design de inimigo, etc. |

---

## 14. Observações Finais

- **Não marcar animações como produzidas** quando o sistema atualmente usa sprites *idle* como *fallback* (protótipo).
- **Espelhamento de outros personagens** (anjos, arcanjos, NPCs) permanece `PENDENTE` — designs assimétricos podem exigir sprites dedicados.
- **Tipos específicos de inimigos, itens, fauna e minibosses** sugeridos no checklist não constituem automaticamente requisitos aprovados.
- Priorização de produção ver `springs.md` seção 20 e `04_ROADMAP.md` (TAREFA 008.1).
- Tamanho padrão dos sprites, quantidade de frames e resolução: `PENDENTE` — definir na TAREFA 008.1.
- Itens marcados com (D-038 a D-042) foram adicionados em 26/12/2026 a partir de decisões aprovadas pelo criador e ainda não foram produzidos.
