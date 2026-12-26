# 08 — Direção de Arte (ART DIRECTION)

> **Legenda de status:** `CONFIRMADO` — decisão aprovada pelo criador · `PROPOSTO` — recomendação técnica aguardando validação · `PENDENTE` — informação ainda não definida.
> Este documento consolida a direção visual definida no Game Design v1.1 e no pacote de contextualização. **Não substitui a produção artística humana.**

---

## 1. Identidade Visual — `CONFIRMADO`

| Aspecto | Definição |
|---|---|
| **Estilo geral** | Fantasia sombria bíblica e pós-apocalíptica, com terror religioso, melancolia e tema ambiental |
| **Cenários** | 3D estilizados/pixelados, estética de diorama/maquete, pixel art detalhada (pixels menores, não grossa) |
| **Personagens** | 2D pixel art como recortes de papel ("paper cutout") inseridos no mundo 3D |
| **Câmera** | Inclinada (perspectiva isométrica/oblíqua), acompanha o personagem, muda ângulo/posição em áreas específicas |
| **Direções visuais** | Protagonista em **oito direções** (setores de 45°) com histerese de 5°; três direções esquerdas espelhadas horizontalmente (implementado na TAREFA 003.1) |
| **Iluminação/atmosfera** | Cinematográfica, shaders, cores variam conforme região; alta otimização para 30 FPS estáveis em GPU integrada |
| **Interface** | Medieval/religiosa; diálogos com retratos, cenas cinematográficas na Godot, ilustrações especiais em eventos importantes; caderno/codex do protagonista (capítulo desenhado, animação de save, descobertas) e notificação no canto superior direito (26/12/2026) |

---

## 2. Premissa Narrativa Refletida na Arte — `CONFIRMADO`

- Humanidade devastou a Terra e negou Deus → mundo em ruínas, corrupção visual
- Sete trombetas soaram, anjos desceram para punir (não salvar) → presença opressiva, arquitetura celestial corrompida
- Anjos dominam aldeias, consomem humanos aos 30 anos → aldeias oprimidas, símbolos religiosos distorcidos
- Protagonista: garoto em aldeia controlada → visual frágil, expressão de vulnerabilidade
- Leão visível apenas ao protagonista (natureza verdadeira indefinida) → aparece visualmente apenas para o jogador, design ambíguo (realista, medonho)
- Jornada para o Éden com restauração gradual → transição visual de destruição para restauração
- Confrontos com arcanjos e Deus → escalas épicas, efeitos de luz sagrada e julgamento
- Rota bondosa vs. cruel → variações de paleta e estado do protagonista (corrompido)

---

## 3. Referências Visuais Aprovadas — `CONFIRMADO`

| Referência | Uso |
|---|---|
| **Hades** (Supergiant Games) | Movimento em 8 direções, perspectiva inclinada, combate/ambiente |
| **Mega Man** | Estrutura de capítulos sequenciais com chefes (arcanjos) |
| **Dark Souls / Bloodborne** | Atmosfera opressiva, design de chefes, narrativa ambiental |
| **Pixel art detalhada** (ex.: *Owlboy*, *Eastward*, *Hyper Light Drifter*) | Qualidade de pixel art, pixels menores, leitura de silhueta |
| **Diorama/maquete 3D** | Estética de cenários, transição regional, sensação de "mundo em miniatura" |

---

## 4. Regras de Produção Artística — `CONFIRMADO`

| Regra | Detalhamento |
|---|---|
| **Arte final humana** | Desenho manual, modelagem em Blender, assets gratuitos com licenças adequadas. **IA não produz assets finais** (pode gerar referências visuais e ajudar na programação/organização). Exceção D-037: agente `sprites`, com aprovação do criador (ver `docs/art/STYLE_GUIDE.md`). |
| **Resolução dos sprites** | `PENDENTE` — definir tamanho padrão (ex.: 32×64, 64×128) e consistência entre personagens |
| **Frames por animação** | `PENDENTE` — definir quantidade mínima por tipo (idle, walk, run, crouch, dodge, attack, hurt, death) |
| **Direções completas vs. espelhamento** | Protagonista: **5 desenhadas + 3 espelhadas** (confirmado). **Outros personagens: `PENDENTE`** — designs assimétricos (anjos, arcanjos, NPCs) podem não suportar espelhamento simples. |
| **TileMap 2D vs. 3D modular** | HERD usa ambientes 3D; **não presumir TileMap 2D como arquitetura definitiva**. Tilesets servem como texturas/materiais para meshes 3D e cenas modulares. |
| **Paleta de cores** | Sugestões em `docs/11_COLOR_PALETTES.md` — **sujeitas a aprovação artística**, não finalizadas |
| **Licenças de assets gratuitos** | Apenas assets com licenças compatíveis (CC0, MIT, OGA-BY 3.0, etc.). Verificar antes de integrar. |
| **Blender para modelagem** | Permitido para blocos modulares, estruturas, props 3D simples. Pipeline: Blender → glTF → Godot. |

---

## 5. Parâmetros Artísticos Ainda Não Definidos — `PENDENTE`

- [ ] Resolução padrão dos sprites (base e variações)
- [ ] Quantidade de frames por animação por tipo de personagem
- [ ] Quais personagens/inimigos usam 8 direções completas vs. espelhamento vs. billboard restrito
- [ ] Tamanho de tiles/texturas para materiais 3D
- [ ] Renderizador definitivo (Forward+ confirmado, mas perfil gráfico baixo/médio/alto `PENDENTE`)
- [ ] Tratamento de pixel art na Godot (filtro Nearest confirmado, mipmaps/anisotropia `PENDENTE`)
- [ ] Sombras: tempo real vs. baked vs. projetadas (performance em GPU integrada)
- [ ] Efeitos de partícula: shaders vs. sprites animados
- [ ] Pipeline de importação:命名 convenção, estrutura de pastas em `Assets/`
- [ ] LODs para meshes 3D distantes
- [ ] Atlases de textura: packing automático vs. manual

---

## 6. Metas de Desempenho Relacionadas à Arte — `CONFIRMADO`

- **Meta**: 30 FPS estáveis em hardware modesto (i5 11ª gen, 8 GB RAM, GPU Intel integrada)
- **Orçamento aproximado**: 33,3 ms/frame
- **Restrições**:
  - Evitar overdraw excessivo (transparências, camadas de sprites)
  - Limitar contagem de draw calls (atlases, batching)
  - Texturas potência-de-dois, compressão adequada
  - Shaders leves; evitar loops complexos em fragment
  - Particle systems com contagem controlada
  - Lightmaps/baked lighting onde possível

---

## 7. Integração com Documentos Especializados

| Documento | Conteúdo |
|---|---|
| `docs/09_SPRITE_CHECKLIST.md` | Checklist detalhado de sprites por personagem/tipo com checkboxes |
| `docs/10_TILESET_CHECKLIST.md` | Checklist de tilesets, materiais, meshes 3D, biomas, variações transformadas |
| `docs/11_COLOR_PALETTES.md` | Códigos HEX organizados por região/tema (sugestões iniciais) |
| `docs/01_GAME_DESIGN.md` | Narrativa, mecânicas e decisões de design que fundamentam a arte |
| `docs/03_SYSTEMS.md` | Sistemas implementados/pendentes que demandam assets visuais |

---

## 8. Observações Finais

- Este documento **não fixa** resolução de sprites, tamanho de tiles, quantidade de frames, renderizador definitivo ou paletas finais sem aprovação explícita.
- A produção artística segue o princípio: **arte final humana**, IA apenas para referências/programação.
- O checklist em `sprites.md` (raiz do projeto) serviu como fonte para os checklists especializados; mantê-lo como histórico.
- Próxima etapa de arte: **TAREFA 008.1 — Padronização artística e integração dos sprites do protagonista** (ver `04_ROADMAP.md`).
