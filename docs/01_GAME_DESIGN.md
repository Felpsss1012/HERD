# 01 — Game Design Consolidado (GDD v1.1)

> **Legenda de status:** `CONFIRMADO` — decisão aprovada pelo criador · `PROPOSTO` — recomendação técnica aguardando validação · `PENDENTE` — informação ainda não definida.
> Consolidação baseada em docs/01_GAME_DESIGN.md do commit c8c63f9 como fonte histórica disponível no repositório (TAREFA 006.2). O pacote externo integral não foi consultado diretamente; não declarar equivalência absoluta com documentos externos não comparados. Não reconstruir decisões ausentes por inferência.

---

## 1. Premissa, Narrativa e Tom — `CONFIRMADO`

- **Fantasia sombria bíblica e pós-apocalíptica**, com terror religioso, melancolia e tema ambiental.
- A humanidade devastou a Terra e negou Deus; soaram **sete trombetas**, o céu se abriu, e **anjos desceram para punir a humanidade, em vez de salvá-la**.
- **Anjos dominam aldeias** e consomem humanos quando completam 30 anos.
- **Protagonista**: um garoto preso em uma aldeia controlada por anjos. No começo dorme sob uma árvore; um **leão realista de quatro patas que fala** o desperta. Um amigo o leva à aldeia no tutorial. Ele conversa com os pais; estes o ajudam a escapar e **são mortos por anjos**. Começa então a jornada pelos capítulos.
- **Objetivo principal**: chegar ao **Paraíso/Éden**, com restauração gradual do mundo e temática de preservação ambiental (ODS 13 e 15 como referências; enquadramento exato `PENDENTE`).
- **Aldeias e regiões** apresentam narrativas próprias, algumas sobre os sete pecados capitais, falsos líderes, traição e conflitos humanos. NPCs podem dar dicas, equipamentos e missões.

---

## 2. Leão — `CONFIRMADO` e `PENDENTE`

| Aspecto | Status | Detalhamento |
|---|---|---|
| **Visibilidade e fala** | `CONFIRMADO` | Somente o protagonista consegue ver o leão. O leão fala com ele e influencia suas decisões. Para o jogador, aparece visualmente durante a exploração. |
| **Função** | `CONFIRMADO` | Comenta acontecimentos e tenta influenciar escolhas de matar/poupar; protagonista pode dialogar, confrontar, aceitar ou rejeitar conselhos. Prejudica/manipula e desafia fé e decisões; não necessariamente mente o tempo todo. |
| **Natureza verdadeira** | `PENDENTE` | Permanece indefinida. Não afirmar que seja alucinação, entidade imaginária ou criação psicológica. Documentos históricos podem ter usado "existe na mente do protagonista"; essa formulação registra ambiguidade percebida, não uma explicação ontológica definitiva. |
| **Rota bondosa** | `CONFIRMADO` | Leão tenta matar o protagonista → confronto. Se protagonista matar → leão morre. Se tentar poupar → leão tira a própria vida. |
| **Outras rotas** | `PENDENTE` | **Não inventar** o que acontece com o leão em outras rotas nem a natureza física/psicológica do confronto. |

---

## 3. Estrutura do Mundo — `CONFIRMADO`

| Elemento | Definição |
|---|---|
| **Progressão** | Aventura linear em **capítulos sequenciais**, **sem retorno aos capítulos anteriores**. Referência informal: Mega Man; descrição explícita: progressão sequencial. |
| **Capítulo** | Cada capítulo possui aldeia(s), NPCs, exploração, desafios e **exatamente um arcanjo principal**. Após confronto com esse arcanjo, o capítulo termina e o próximo começa. Minibosses e arcanjos secundários podem aparecer. |
| **Arcanjos principais** | Pelo menos **5 desejados**, incluindo **Miguel, Gabriel e Rafael**; lista definitiva e quantidade de capítulos `PENDENTE`. |
| **Aldeias** | NPCs com histórias/diálogos, missões secundárias, comércio/equipamentos, ocupação por anjos, segredos/puzzles, locais seguros. |
| **Missões secundárias** | Conteúdo narrativo complementar; **não alteram julgamento final**; não precisam dar benefícios/malefícios significativos à campanha principal. Como não há retorno, missões podem ficar para trás. Regra de aviso antes de avançar: `PENDENTE`. |
| **Evolução** | Por aprender novas mecânicas de interação, furtividade, equipamentos, ferramentas e habilidades exploratórias. **XP/níveis tradicionais não aprovados** (mencionados como possibilidade, mas preferência por crescimento via mecânicas). Resolver antes de implementar. |
| **Recursos previstos** | Inventário, moedas/comércio, itens de puzzles, colecionáveis narrativos. Vida/cura: **não explicitamente escolhidos** na entrevista; sistema exato `PENDENTE`. |

---

## 4. Movimento, Câmera e Furtividade — `CONFIRMADO`

| Sistema | Detalhamento |
|---|---|
| **Movimentação** | Livre em **oito direções** (perspectiva inclinada/isométrica, semelhante a Hades). Caminhar, correr, agachar/esconder-se, esquivar/rolar, empurrar/arrastar objetos, carregar/arremessar objetos. |
| **Pulo** | **Não há salto**. Escadas e caminhos elevados acessíveis por percurso desenhado. Escalada livre sobre caixas `PENDENTE`. |
| **Câmera** | Acompanha suavemente; muda ângulo/posição em áreas específicas. `OverviewCamera` reservada para áreas especiais. |
| **Inimigos (percepção)** | Visão por cones, audição de passos/objetos, suspeita gradual, indicadores sobre a cabeça, alterações sonoras/musicais, comunicação de alertas. Patrulham, perseguem, tentam matar; podem escapar e se esconder novamente. |
| **Navegação inimigos** | Devem buscar caminhos alternativos quando rotas bloqueadas, permitindo atraí-los para armadilhas. Solução: navegação dinâmica vs. eventos manuais `PENDENTE`. |
| **Objetos interativos** | Destacados por aura/contorno; caixas móveis visualmente diferentes de elementos estáticos. |

---

## 5. Combate Ambiental — `CONFIRMADO`

| Aspecto | Detalhamento |
|---|---|
| **Ênfase** | Furtividade e uso do cenário, **não combate direto poderoso**. |
| **Ações do jogador** | Arremessar pedras/objetos, distrair inimigos, derrubar árvores/estruturas, usar armadilhas, empurrar inimigos para perigos, manipular água/fogo. |
| **Arcanjos principais** | Confrontos em **múltiplas fases** com armadilhas ambientais; ao final, ficam debilitados. Jogador escolhe **matar** (crava faca) ou **poupar** (perdoa e vai embora, deixando arcanjo para trás). |
| **Anjos comuns** | Geralmente cruéis e obedientes aos arcanjos; **alguns ajudam humanos secretamente**. |
| **Consequências** | Escolhas principais podem afetar final, leão, dificuldade futura, estado ambiental; descobertas posteriormente, **sem julgamento moral imediato**. |
| **Pendências** | Como arcanjos poupados repercutem; quais inimigos comuns são poupáveis. |

---

## 6. Transformação Regional da Realidade — `CONFIRMADO`

| Regra | Detalhamento |
|---|---|
| **Escopo** | Esferas específicas permitem transformar **apenas uma região**, não todo o mundo, não livremente a qualquer instante. |
| **Descoberta** | Protagonista descobre uma esfera na exploração; outra esfera na região transformada permite retornar à realidade anterior. |
| **Alternância** | Ilimitada, reversível, **sem custo estabelecido**. Protagonista permanece na **mesma posição** durante a mudança. |
| **Mudanças** | Terreno, vegetação, aparência, objetos, obstáculos, caminhos, condições ambientais (água, vento, fogo), iluminação, som, atmosfera. |
| **Inimigos** | Adaptam rotas ao novo cenário; alguns resistem à transformação. **Não decidido** que inimigos desaparecem ou são substituídos. |
| **Usos** | Puzzles/rotas, armadilhas, fugas, segredos/recursos, chefes, recuperação ambiental. |
| **Exemplos** | Floresta ↔ Oceano; Deserto ↔ Floresta; Solo ↔ Céu/ilhas flutuantes; Terra destruída ↔ Terra restaurada. |
| **PENDENTE CRÍTICO** | O que ocorre se terreno desaparece sob o protagonista; como preservar posicionamento/colisões/objetos/inimigos durante trocas; como garantir acesso à esfera de retorno; como diferenciar transformações reversíveis da restauração ambiental por ações permanentes. |

---

## 7. Meio Ambiente e Restauração — `CONFIRMADO`

- Protagonista restaura a natureza aos poucos com **ações pequenas**: plantar árvores, ajudar animais/plantas/ecossistemas, resolver problemas ambientais nas aldeias. Consequências aparecem no cenário.
- **Não presumir** equivalência à transformação reversível por esferas.
- Persistência das melhorias e vínculo com moralidade principal: `PENDENTE`.

---

## 8. Derrota, Checkpoint e Salvamento — `CONFIRMADO`

| Regra | Detalhamento |
|---|---|
| **Derrota** | Protagonista volta a um **checkpoint específico**. Não vai para prisão nem perde recursos por padrão como punição. |
| **Checkpoints** | Em áreas específicas do cenário; podem associar-se à entrada de regiões e marcos após chefes. Regra exata de ativação: `PENDENTE`. |
| **Salvamento manual** | **NÃO cria checkpoint**. Ao carregar partida salva, protagonista reaparece **exatamente onde salvou**, não no checkpoint. |
| **Persistência** | Necessário preservar estado relevante de cenário, inimigos, transformações, objetos e missões. Detalhar persistência e segurança de locais de salvamento: `PENDENTE`. |

---

## 9. Desfecho — `CONFIRMADO` e `PENDENTE`

| Aspecto | Status | Detalhamento |
|---|---|---|
| **Encontro com Deus** | `CONFIRMADO` | **Todos os jogadores enfrentam Deus**, independentemente das escolhas. Luta de sobrevivência: esquivas, ataques, contra-ataques, até Deus parar de atacar. Ele conversa, considera que já foi suficiente e vai embora. **Não há opção de matar ou poupar Deus**. Anjos permanecem inicialmente, mas vão embora aos poucos. |
| **Acesso ao Éden** | `CONFIRMADO` | Depende das **escolhas principais**, não de missões secundárias. |
| **Rota bondosa** | `CONFIRMADO` | Protagonista entra no Éden, encontra segurança, é acolhido por outros humanos (comida, água). |
| **Rota cruel** | `CONFIRMADO` | Protagonista encontra **versão corrompida de si mesmo** e a enfrenta. **Há um outro final depois dessa luta, mas o usuário não o descreveu. Não inventar o desfecho.** |
| **Estrutura geral** | `CONFIRMADO` | Final principal com variações; limiar de moralidade, rotas mistas, relação entre leão e duplo corrompido: `PENDENTE`. |

---

## 10. Direção Visual — `CONFIRMADO` (versão 1.1)

| Aspecto | Definição |
|---|---|
| **Cenários** | 3D estilizado/pixelado, estética diorama/maquete, **pixel art detalhada, pixels menores** (não grossa). |
| **Personagens** | 2D pixel art como **recortes de papel** inseridos no mundo 3D. Acompanham orientação da câmera; arte adequada à direção (frente, costas, lados). **8 direções visuais** (5 desenhadas + 3 espelhadas para protagonista). Equilíbrio billboard vs. sprites direcionais: definir tecnicamente. |
| **Câmera** | Inclinada, acompanhando personagem, mudando em pontos específicos. |
| **Atmosfera** | Fantasia sombria, melancolia, terror religioso, opressão; cores variam por região; iluminação cinematográfica e shaders; **alta otimização** para 30 FPS estáveis. |
| **Interface** | Medieval/religiosa; diálogos com retratos, cenas cinematográficas Godot, ilustrações especiais em eventos importantes. |
| **Arte final** | **Produzida por humanos** (desenho manual, Blender, assets gratuitos licenciados). IA: referências visuais e programação/organização; **não assets finais**. |
| **Plataformas** | Windows e Linux. Hardware mínimo, resolução interna, renderizador, tratamento de pixel art, sombras, efeitos, perfis gráficos: `PENDENTE`. |
| **Sugestões técnicas anteriores** | NÃO são decisões finais: `AnimatedSprite3D`, 4 vistas, billboard eixo vertical, Nearest, perfis baixo/médio/alto, modelos Blender simples, testes FPS. Validar com protótipo. |

---

## 11. Riscos e Ambiguidões Prioritárias — `CONFIRMADO`

1. **Escopo muito grande** para desenvolvimento individual → recomenda *vertical slice*.
2. Regras de sprite direcional vs. câmera/billboard, resolução, consistência visual.
3. Transformação segura de terreno, física, navegação, persistência, esfera de retorno.
4. Salvamento manual exato vs. checkpoint, estado de mundo ao morrer/recarregar.
5. XP/níveis (provavelmente não), vida/cura, habilidades, curva de progressão.
6. Missões secundárias perdíveis e aviso antes de avançar capítulo.
7. Rotas morais, leão em rota cruel, final do duplo corrompido, consequências de poupar arcanjos.
8. Quantos capítulos e quais arcanjos; critérios de término e progressão.
9. Orçamento de performance realista e testes Windows/Linux em GPU integrada.
10. Licenças de assets e pipeline de produção artística humana.

---

## 12. Próximos Passos — SEM PROGRAMAR AINDA

A) Confirmar se este registro corresponde à visão e resolver ambiguidades de maior impacto por entrevistas focadas.
B) Produzir documento de visão, GDD modular, regras técnicas, matriz de decisões e riscos.
C) Escolher **fatia vertical pequena**: cenário curto com personagem 2D no 3D, movimento/câmera, guarda com percepção básica, objeto para distrair, checkpoint/salvamento, **uma** troca regional simples. Seleção final aprovada pelo usuário.
D) Só após autorização, preparar arquitetura Godot e prompts pequenos para OpenCode com critérios de aceite, Git e testes; revisar cada entrega antes da seguinte.

---

## 13. Referências entre Documentos

| Documento | Conteúdo Relacionado |
|---|---|
| `docs/00_GAME_VISION.md` | Visão geral consolidada |
| `docs/02_TECHNICAL_ARCHITECTURE.md` | Arquitetura técnica, engine, renderização, física |
| `docs/03_SYSTEMS.md` | Sistemas implementados/previstos com estados |
| `docs/04_ROADMAP.md` | Tarefas concluídas, próximas, fora de escopo |
| `docs/05_DECISIONS.md` | Decisões técnicas e de design com IDs |
| `docs/06_PROGRESS.md` | Histórico de tarefas, validações, Git |
| `docs/07_AI_HANDOFF.md` | Estado compacto para próxima sessão |
| `docs/08_ART_DIRECTION.md` | Direção visual, regras de produção |
| `docs/09_SPRITE_CHECKLIST.md` | Sprites por personagem/tipo |
| `docs/10_TILESET_CHECKLIST.md` | Tilesets, materiais, meshes, biomas, mapas |
| `docs/11_COLOR_PALETTES.md` | Paletas por bioma/tema (sugestões) |
