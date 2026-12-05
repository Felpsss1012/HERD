# 01 — Game Design (GDD)

> **Legenda de status:** `CONFIRMADO` · `PROPOSTO` · `PENDENTE`.

## Situação atual

Este documento contém o pacote de contextualização do Game Design v1.1 recebido do criador. A **consolidação integral** (estrutura prevista ao final deste arquivo) permanece `PENDENTE` e será feita em tarefa específica, sem reconstruir informações por suposição.

# PACOTE DE CONTINUAÇÃO — JOGO GODOT + OPENCODE

**Game Design v1.1 | 22/11/2026 | Estado: contextualização inicial concluída; pré-produção pendente**

## 0. Instruções para o próximo assistente

Atue como entrevistador de game design, organizador do projeto, arquiteto técnico e revisor crítico. Não escreva código, não gere prompts para agentes nem inicie implementação até autorização explícita do usuário. Preserve as decisões confirmadas, identifique ambiguidades, questione custos de escopo e não transforme sugestões em decisões. Trabalhe em português brasileiro. Ao final de cada resposta, recomende explicitamente continuar no chat atual ou abrir um novo, considerando desgaste do contexto. Quando houver migração, forneça novo pacote autossuficiente. O usuário quer usar OpenCode para codificar na Godot e deseja documentação, etapas pequenas, testes e validação antes de avançar. Termine respostas com “piu”, conforme preferência anterior.

## 1. Ambiente e fluxo de trabalho

- Motor: Godot, projeto existente com `project.godot` na raiz. Versão exata da Godot ainda não confirmada (planejamento considera Godot 4.x).
- OpenCode já foi apontado para a pasta do projeto e o usuário confirmou que funcionou. Um `AGENTS.md` com diretrizes gerais foi fornecido e aparentemente aceito; confirmar seu conteúdo atual antes de depender dele. Agentes especializados em `.opencode/agents/` ainda não foram confirmados como criados.
- Linguagem de programação sugerida anteriormente: GDScript. O usuário quer agentes de IA programando, mas artes finais feitas por pessoas.
- Computador anteriormente descrito: Windows, Acer Aspire 5, Intel i5 11ª geração, 8 GB RAM, vídeo integrado; verificar condições atuais e versão Godot antes de fixar parâmetros de renderização.
- Alvos de lançamento: Windows e Linux; objetivo visual 30 FPS estáveis, com gráficos elaborados porém otimizados.
- Documentação proposta, ainda NÃO confirmada como criada: `docs/00_GAME_VISION.md`, `01_GAME_DESIGN.md`, `02_TECHNICAL_ARCHITECTURE.md`, `03_SYSTEMS.md`, `04_ROADMAP.md`, `05_DECISIONS.md`, `06_PROGRESS.md`, `07_AI_HANDOFF.md`.

## 2. Premissa, narrativa e tom — CONFIRMADO

- Fantasia sombria bíblica e pós-apocalíptica, com terror religioso, melancolia e tema ambiental. A humanidade devastou a Terra e negou Deus; soaram sete trombetas, o céu se abriu, e anjos desceram para punir a humanidade, em vez de salvá-la.
- Anjos dominam aldeias e consomem humanos quando completam 30 anos.
- Protagonista: um garoto preso em uma aldeia controlada por anjos. No começo dorme sob uma árvore; um leão realista de quatro patas que fala o desperta. Um amigo o leva à aldeia no tutorial. Ele conversa com os pais; estes o ajudam a escapar e são mortos por anjos. Começa então a jornada pelos capítulos.
- Objetivo principal: chegar ao Paraíso/Éden, com restauração gradual do mundo e temática de preservação ambiental (ODS 13 e 15 foram consideradas referências; enquadramento exato não finalizado).
- Aldeias e regiões apresentam narrativas próprias, algumas sobre os sete pecados capitais, falsos líderes, traição e conflitos humanos. NPCs podem dar dicas, equipamentos e missões.

## 3. Leão — CONFIRMADO e PENDENTE

- Leão existe apenas na mente do protagonista: ninguém mais o vê. Para o protagonista/jogador, aparece visualmente durante a exploração. Comenta acontecimentos e tenta influenciar escolhas de matar/poupar; o protagonista pode dialogar, confrontar, aceitar ou rejeitar conselhos.
- Sua função é prejudicar/manipular e desafiar fé e decisões; não necessariamente mente o tempo todo. Sua identidade ontológica exata não foi definida além de ser uma criatura na mente do protagonista.
- Em uma rota em que o protagonista foi bondoso ao longo de todo o jogo, o leão tenta matá-lo e há confronto. Se o protagonista escolher matá-lo, mata-o; se tentar poupá-lo, o leão tira a própria vida. **Não inventar** o que acontece com o leão em outras rotas ou a natureza física/psicológica do confronto.

## 4. Estrutura do mundo — CONFIRMADO

- Aventura linear em capítulos sequenciais, **sem retorno aos capítulos anteriores**. O usuário citou Mega Man como referência informal, mas descreveu explicitamente progressão sequencial; não presumir seleção livre de fases.
- Cada capítulo possui aldeia(s), NPCs, exploração, desafios e **exatamente um arcanjo principal**; após o confronto com esse arcanjo, o capítulo termina e o próximo começa. Outros minibosses e até outros arcanjos secundários podem aparecer.
- Progressão entre capítulos por missões principais e confrontos com arcanjos (derrotados ou poupados). Pelo menos cinco arcanjos principais desejados, incluindo Miguel, Gabriel e Rafael; lista definitiva e quantidade de capítulos ainda pendentes.
- Aldeias: NPCs com histórias e diálogos, missões secundárias, comércio/equipamentos, ocupação por anjos, segredos/puzzles e locais seguros.
- Missões secundárias são **conteúdo narrativo complementar**, não alteram julgamento final e não precisam dar benefícios ou malefícios significativos à campanha principal. Como não há retorno, missões podem ficar para trás; regra de aviso antes de avançar ainda pendente.
- Evolução por aprender novas mecânicas de interação, furtividade, equipamentos, ferramentas e habilidades exploratórias. XP/níveis tradicionais **não foram aprovados**: o usuário mencionou como possibilidade de compensação por combates, mas prefere crescimento por novas mecânicas. Resolver antes de implementar.
- Recursos previstos: inventário, moedas/comércio, itens de puzzles e colecionáveis narrativos. Vida/cura não foram explicitamente escolhidos na entrevista, apesar de haver derrotas; sistema exato pendente.

## 5. Movimento, câmera e furtividade — CONFIRMADO

- Movimentação livre em oito direções, semelhante à de Hades, em perspectiva inclinada/isométrica. Caminhar, correr, agachar/esconder-se, esquivar/rolar, empurrar/arrastar objetos, carregar/arremessar objetos.
- **Não há salto.** Escadas e caminhos elevados podem ser usados se forem acessíveis por percurso desenhado. Escalada livre sobre caixas não está confirmada.
- Câmera acompanha suavemente e muda ângulo/posição em áreas específicas.
- Inimigos usam visão por cones, audição de passos/objetos, suspeita gradual, indicadores sobre a cabeça, alterações sonoras/musicais e comunicação de alertas. Patrulham, perseguem e tentam matar o protagonista, que pode escapar e se esconder novamente.
- Inimigos devem poder procurar caminhos alternativos quando rotas são bloqueadas, permitindo atraí-los para armadilhas. Solução de navegação dinâmica versus eventos projetados manualmente ainda pendente.
- Objetos interativos destacados por aura/contorno; caixas móveis visualmente diferentes de elementos estáticos.

## 6. Combate ambiental — CONFIRMADO

- Ênfase em furtividade e uso do cenário, não em combate direto poderoso. Jogador pode arremessar pedras/objetos, distrair inimigos, derrubar árvores/estruturas, usar armadilhas, empurrar inimigos para perigos e manipular condições como água e fogo.
- Arcanjos principais: confrontos em múltiplas fases com armadilhas ambientais; ao final, ficam debilitados. O jogador escolhe **matar** (protagonista crava uma faca) ou **poupar** (perdoa e vai embora, deixando o arcanjo para trás).
- Anjos comuns geralmente cruéis e obedientes aos arcanjos; alguns ajudam humanos secretamente.
- Consequências de escolhas principais podem afetar final, leão, dificuldade futura e estado ambiental, descobertas posteriormente, sem julgamento moral imediato.
- Ainda não definido como arcanjos poupados repercutem, nem quais inimigos comuns são poupáveis.

## 7. Transformação regional da realidade — CONFIRMADO

- Esferas específicas do mapa permitem transformar **apenas uma região**, não todo o mundo e não livremente a qualquer instante. O protagonista descobre uma esfera na exploração; uma outra esfera na região transformada permite retornar à realidade anterior.
- Alternância ilimitada, reversível e sem custo estabelecido. Protagonista permanece na **mesma posição** durante a mudança.
- Mudam terreno, vegetação, aparência, objetos, obstáculos, caminhos, condições ambientais (água, vento, fogo), iluminação, som e atmosfera.
- Inimigos adaptam rotas ao novo cenário; alguns resistem à transformação. Não foi decidido que inimigos desaparecem ou são substituídos.
- Usos: puzzles/rotas, armadilhas, fugas, segredos/recursos, chefes e recuperação ambiental.
- Exemplos: floresta ↔ oceano; deserto ↔ floresta; solo ↔ céu/ilhas flutuantes; Terra destruída ↔ Terra restaurada.
- PENDENTE CRÍTICO: o que ocorre se o terreno desaparece sob o protagonista, como preservar posicionamento/colisões, objetos e inimigos durante trocas, como garantir acesso à esfera de retorno e como diferenciar transformações reversíveis da restauração ambiental por ações permanentes.

## 8. Meio ambiente — CONFIRMADO

- Protagonista restaura a natureza aos poucos com ações pequenas, como plantar árvores, ajudar animais, plantas e ecossistemas e resolver problemas ambientais nas aldeias. Consequências aparecem no cenário.
- Não presumir que isso seja equivalente à transformação reversível por esferas. Persistência das melhorias e vínculo com moralidade principal precisam ser detalhados.

## 9. Derrota, checkpoint e salvamento — CONFIRMADO

- Após derrota, protagonista volta a um **checkpoint específico**. Não vai para prisão nem perde recursos por padrão como punição de derrota.
- Checkpoints ficam em áreas específicas do cenário; podem ser associados à entrada de regiões e marcos após chefes, mas a regra exata de ativação precisa ser formalizada.
- **Salvar manualmente NÃO cria checkpoint.** Ao carregar uma partida salva, o protagonista reaparece **exatamente onde salvou**, não no checkpoint. É necessário preservar estado relevante de cenário, inimigos, transformações, objetos e missões; detalhar persistência e segurança de locais de salvamento.

## 10. Desfecho — CONFIRMADO e PENDENTE

- **Todos os jogadores enfrentam Deus**, independentemente das escolhas. A luta é de sobrevivência: esquivas, ataques e contra-ataques, até que Deus pare de atacar. Ele conversa com o protagonista, considera que já foi suficiente e vai embora. **Não há opção de matar ou poupar Deus.** Anjos ainda permanecem inicialmente, mas vão embora aos poucos.
- O acesso ao Éden/Paraíso depende das escolhas principais, não de missões secundárias.
- Rota bondosa: protagonista entra no Éden, encontra segurança e é acolhido por outros humanos, que lhe dão comida e água.
- Rota cruel: protagonista encontra uma versão corrompida de si mesmo e a enfrenta. **Há um outro final depois dessa luta, mas o usuário não o descreveu. Não inventar o desfecho.**
- Estrutura geral é um final principal com variações; limiar de moralidade, rotas mistas e relação entre leão e duplo corrompido não definidos.

## 11. Direção visual — CONFIRMADO, versão 1.1

- Cenários em **3D estilizado/pixelado**, com estética de diorama/maquete e **pixel art detalhada, pixels menores**, não pixel art grossa.
- Personagens em **2D pixel art como recortes de papel** inseridos no mundo 3D. Devem acompanhar a orientação da câmera e mostrar arte adequada à direção do movimento (frente, costas, lados). O usuário aceitou a proposta de quatro direções visuais iniciais; diagonais específicas são opcionais e ainda não aprovadas. Definir tecnicamente o equilíbrio entre billboard e sprites direcionais, evitando orientação contraditória.
- Câmera inclinada, acompanhando personagem e mudando em pontos específicos.
- Fantasia sombria, melancolia, terror religioso e opressão; cores variam conforme região; iluminação cinematográfica e shaders, mas **alta otimização** para meta de 30 FPS estáveis.
- Interface medieval/religiosa; diálogos com retratos, cenas cinematográficas dentro da Godot e ilustrações especiais em eventos importantes.
- **Arte final produzida por humanos** (desenho manual, Blender, assets gratuitos com licenças adequadas). IA pode gerar referências visuais e ajudar na programação/organização, mas **não produzirá assets finais**. Essa decisão substitui resposta anterior que admitia arte gerada por IA.
- Windows e Linux são plataformas-alvo. Hardware mínimo, resolução interna, renderizador, tratamento de pixel art, sombras, efeitos e perfis gráficos ainda não fechados.
- Sugestões técnicas anteriores NÃO são decisões finais: `AnimatedSprite3D`, sprites direcionais de 4 vistas, billboard restrito ao eixo vertical, filtragem Nearest, níveis gráficos baixo/médio/alto, modelos Blender simples e testes de FPS. Validar com protótipo.

## 12. Riscos e ambiguidades prioritárias

1. Escopo muito grande para desenvolvimento individual: capítulos, aldeias, múltiplos arcanjos, IA furtiva, puzzles ambientais, mudança regional de realidade, chefes em fases, cinemáticas e arte manual. Recomendar **vertical slice** antes de produção em escala.
2. Definir regras de sprite direcional versus câmera/billboard, resolução e consistência visual.
3. Definir transformação segura de terreno, física, navegação e persistência, inclusive esfera de retorno.
4. Definir salvamento manual exato versus checkpoint, estado de mundo e comportamento ao morrer/recarregar.
5. Resolver XP/níveis (provavelmente não necessários), vida/cura, habilidades e curva de progressão.
6. Resolver missões secundárias perdíveis e aviso antes de avançar capítulo.
7. Detalhar rotas morais, leão em rota cruel, final do duplo corrompido e consequências de poupar arcanjos.
8. Definir quantos capítulos e quais arcanjos; critérios de término e progressão.
9. Estabelecer orçamento de performance realista e testes Windows/Linux, sobretudo em GPU integrada.
10. Licenças dos assets e pipeline de produção artística humana.

## 13. Próximos passos — SEM PROGRAMAR AINDA

A) Confirmar com o usuário se este registro corresponde à visão e resolver ambiguidades de maior impacto por entrevistas focadas, sem repetir decisões tomadas.\
B) Produzir documento de visão, GDD modular, regras técnicas, matriz de decisões e riscos; não afirmar que arquivos foram criados sem verificar.\
C) Escolher uma **fatia vertical pequena**: um cenário curto com personagem 2D no 3D, movimento e câmera, um guarda com percepção básica, objeto para distrair, checkpoint/salvamento e **uma** troca regional simples. A seleção final deve ser aprovada pelo usuário; não pressupor implementação imediata.\
D) Só após autorização, preparar arquitetura Godot e prompts pequenos para OpenCode com critérios de aceite, Git e testes; revisar cada entrega antes da seguinte.

## 14. Mensagem sugerida para iniciar o próximo chat

“Este arquivo contém a contextualização integral do meu jogo Godot + OpenCode até o Game Design v1.1. Leia tudo e trate decisões confirmadas como vinculantes, sem inventar pendências. Quero continuar a pré-produção, resolver ambiguidades críticas e definir um protótipo vertical viável. Não gere código nem prompts de programação até eu autorizar. A cada etapa, questione riscos de escopo e diga se devo continuar neste chat ou abrir outro.”

## Procedimento de importação

1. Colocar o arquivo do GDD v1.1 em `docs/` (ex.: `docs/GDD_v1.1.md`).
2. Transcrever cada decisão aprovada para as seções abaixo, marcando-a como `CONFIRMADO`.
3. Registrar a importação em `05_DECISIONS.md` e `06_PROGRESS.md`.
4. Não alterar sistemas já implementados sem revisar impactos (`AGENTS.md`, Etapa 1 — Análise).

## Estrutura prevista (conteúdo: `PENDENTE`)

### 1. Narrativa e tema
### 2. Mundo e regiões (transformação regional da realidade)
### 3. Exploração
### 4. Furtividade
### 5. Combate ambiental
### 6. Progressão e sistemas conectados
### 7. Arte, áudio e direção de apresentação
### 8. Metas de conteúdo por marco (milestones)

## Referências já conhecidas

| Item | Status | Origem |
|---|---|---|
| Pilares: exploração, furtividade, combate ambiental, transformação regional | `CONFIRMADO` | Instruções da TAREFA 001 |
| Direção visual (diorama 3D + pixel art + personagens 2D direcionais) | `CONFIRMADO` | Instruções da TAREFA 001 |
| Plataformas Windows/Linux e meta de 30 FPS | `CONFIRMADO` | Instruções da TAREFA 001 |
| Demais decisões de game design | `PENDENTE` | GDD v1.1 não importado |


