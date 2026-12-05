# 10 — Checklist de Tilesets e Materiais (TILESET CHECKLIST)

> **Legenda de status:** `CONFIRMADO` — requisito aprovado · `CANDIDATO` — sugestão do checklist artístico, depende de confirmação · `DEPENDENTE` — aguarda decisão futura (biomas definitivos, lista de inimigos, etc.).
> **Fonte:** `sprites.md` (raiz do projeto) seções 14–15 e 19.
> **Importante:** HERD possui **ambientes tridimensionais**; tilesets servem como **texturas de materiais, meshes 3D modulares e cenas**, não presumir TileMap 2D como arquitetura definitiva.
> **Convenção:** [ ] = pendente; [x] = produzido/importado/integrado/validado.
> **Diferenciação:** Sprites 2D (personagens, VFX, UI) vs. Texturas de materiais (albedo, normal, roughness) vs. Meshes 3D modulares (blocos, paredes, props) vs. Cenas modulares (prefabs de áreas).

---

## 1. Texturas de Materiais (Base para Meshes 3D)

### 1.1. Solo / Chão
| Material | Status | Tipo | Uso |
|---|---|---|---|
| Terra seca | [ ] | Textura | Base, aldeias, caminhos |
| Terra escura | [ ] | Textura | Floresta, áreas úmidas |
| Grama curta | [ ] | Textura | Clareiras, bordas |
| Grama alta | [ ] | Textura | Vegetação densa |
| Lama | [ ] | Textura | Pântanos, transições água-terra |
| Areia | [ ] | Textura | Deserto, costa |
| Pedra natural | [ ] | Textura | Rochas, penhascos, ruínas |
| Pedra cortada | [ ] | Textura | Construções, templos, pisos |
| Piso sagrado | [ ] | Textura | Áreas celestiais, arenas de arcanjo |
| Piso de ruína | [ ] | Textura | Templos antigos, áreas corrompidas |
| Madeira | [ ] | Textura | Pontes, plataformas, estruturas |
| Tábuas quebradas | [ ] | Textura | Áreas destruídas |

### 1.2. Bordas / Transições (para blending de materiais)
| Transição | Status | Tipo |
|---|---|---|
| Terra-grama | [ ] | Textura |
| Grama-pedra | [ ] | Textura |
| Areia-pedra | [ ] | Textura |
| Água-terra | [ ] | Textura |
| Lama-terra | [ ] | Textura |
| Ruína-solo | [ ] | Textura |
| Floresta-trilha | [ ] | Textura |

### 1.3. Paredes / Estruturas Verticais
| Material | Status | Tipo |
|---|---|---|
| Parede de pedra | [ ] | Textura |
| Parede de madeira | [ ] | Textura |
| Muro arruinado | [ ] | Textura |
| Parede de templo | [ ] | Textura |
| Parede celestial | [ ] | Textura |
| Rocha grande | [ ] | Textura + Mesh |
| Penhasco | [ ] | Textura + Mesh |
| Coluna | [ ] | Textura + Mesh |
| Cerca | [ ] | Textura + Mesh |
| Grades | [ ] | Textura + Mesh |

### 1.4. Elementos de Navegação (Meshes 3D Modulares)
| Elemento | Status | Tipo |
|---|---|---|
| Escada (mesh modular) | [ ] | Mesh 3D |
| Rampa (mesh modular) | [ ] | Mesh 3D |
| Ponte (mesh modular) | [ ] | Mesh 3D |
| Plataforma (mesh modular) | [ ] | Mesh 3D |
| Degrau (mesh modular) | [ ] | Mesh 3D |
| Passarela (mesh modular) | [ ] | Mesh 3D |
| Piso estreito (mesh modular) | [ ] | Mesh 3D |
| Tile de abismo / vazio (material emissivo) | [ ] | Textura + Shader |

### 1.5. Água / Ambiente (Shaders + Texturas)
| Elemento | Status | Tipo |
|---|---|---|
| Água parada (shader) | [ ] | Shader + Textura |
| Água corrente (shader) | [ ] | Shader + Textura |
| Margem de água | [ ] | Textura |
| Cascata (partículas + shader) | [ ] | VFX |
| Espuma (textura + partícula) | [ ] | Textura + VFX |
| Poça (decals/shader) | [ ] | Shader |
| Névoa de chão (volume/shader) | [ ] | VFX |
| Fogo de chão (partículas) | [ ] | VFX |
| Lava / energia hostil (shader) | [ ] | Shader + VFX |
| Vegetação rasteira (mesh instanciado) | [ ] | Mesh 3D + Textura |

---

## 2. Arquitetura Modular (Cenas / Prefabs)

> Blocos construtivos reutilizáveis para montagem de níveis no editor.

| Prefab | Status | Tipo | Dimensões Sugeridas |
|---|---|---|---|
| Bloco de chão 1×1 | [ ] | Cena | 1×1 m |
| Bloco de chão 2×2 | [ ] | Cena | 2×2 m |
| Bloco de chão 4×4 | [ ] | Cena | 4×4 m |
| Parede reta 1×2 | [ ] | Cena | 1×2 m |
| Parede reta 2×2 | [ ] | Cena | 2×2 m |
| Parede canto 90° | [ ] | Cena | 2×2 m |
| Parede canto 45° | [ ] | Cena | 2×2 m |
| Pilar/coluna 1×1 | [ ] | Cena | 1×1 m |
| Arco / porta | [ ] | Cena | 2×3 m |
| Janela | [ ] | Cena | 1×1.5 m |
| Telhado inclinado | [ ] | Cena | 2×2 m |
| Telhado plano | [ ] | Cena | 2×2 m |
| Escada reta (prefab) | [ ] | Cena | 2×3 m |
| Rampa (prefab) | [ ] | Cena | 2×2 m |
| Ponte (prefab) | [ ] | Cena | 4×2 m |
| Plataforma flutuante | [ ] | Cena | 2×2 m |
| Obstáculo pequeno (rocha, tronco) | [ ] | Cena | 1×1 m |
| Obstáculo médio | [ ] | Cena | 2×2 m |
| Obstáculo grande | [ ] | Cena | 4×4 m |

---

## 3. Tilesets por Bioma (Variações de Materiais + Props)

> Cada bioma combina materiais base + props específicos. **Biomas definitivos `PENDENTE`** — lista baseada no checklist artístico.

### 3.1. Floresta Restaurada
| Asset | Status | Tipo |
|---|---|---|
| Árvores (meshes variados) | [ ] | Mesh 3D |
| Troncos caídos | [ ] | Mesh 3D |
| Arbustos | [ ] | Mesh 3D instanciado |
| Flores | [ ] | Mesh 3D instanciado / Decal |
| Raízes expostas | [ ] | Mesh 3D |
| Cogumelos | [ ] | Mesh 3D instanciado |
| Folhas caídas (decals/partículas) | [ ] | Decal / VFX |
| Pedras musgosas | [ ] | Mesh 3D |
| Vines / trepadeiras | [ ] | Mesh 3D / Decal |

### 3.2. Floresta Corrompida / Destruída
| Asset | Status | Tipo |
|---|---|---|
| Árvores secas / mortas | [ ] | Mesh 3D |
| Raízes sombrias | [ ] | Mesh 3D |
| Vegetação morta | [ ] | Mesh 3D instanciado |
| Espinhos (perigo ambiental) | [ ] | Mesh 3D + Collision |
| Solo apodrecido (material) | [ ] | Textura |
| Névoa tóxica (volume) | [ ] | VFX |
| Estruturas quebradas | [ ] | Mesh 3D |

### 3.3. Deserto
| Asset | Status | Tipo |
|---|---|---|
| Dunas (mesh terreno) | [ ] | Mesh 3D / Heightmap |
| Rocha seca | [ ] | Mesh 3D |
| Ossos / esqueletos | [ ] | Mesh 3D |
| Cacto / vegetação árida | [ ] | Mesh 3D |
| Ruína soterrada | [ ] | Mesh 3D |
| Poeira / areia voando (partículas) | [ ] | VFX |
| Areia úmida (costa) | [ ] | Textura |

### 3.4. Oceano / Costa
| Asset | Status | Tipo |
|---|---|---|
| Rocha costeira | [ ] | Mesh 3D |
| Areia úmida | [ ] | Textura |
| Água rasa (shader) | [ ] | Shader |
| Água profunda (shader) | [ ] | Shader |
| Coral / alga | [ ] | Mesh 3D instanciado |
| Madeira velha / naufrágio | [ ] | Mesh 3D |
| Espuma de onda (shader/partícula) | [ ] | VFX |

### 3.5. Céu / Ilhas Flutuantes / Região Sagrada
| Asset | Status | Tipo |
|---|---|---|
| Nuvem sólida (mesh) | [ ] | Mesh 3D |
| Pedra clara | [ ] | Textura + Mesh |
| Pilares sagrados | [ ] | Mesh 3D |
| Vegetação celestial | [ ] | Mesh 3D |
| Ruína suspensa | [ ] | Mesh 3D |
| Brilho / partículas sagradas | [ ] | VFX |
| Ilhas flutuantes (terreno) | [ ] | Mesh 3D |

### 3.6. Aldeia Humana
| Asset | Status | Tipo |
|---|---|---|
| Parede de casa | [ ] | Textura + Mesh |
| Telhado | [ ] | Mesh 3D |
| Janela | [ ] | Mesh 3D / Decal |
| Porta | [ ] | Mesh 3D |
| Cerca | [ ] | Mesh 3D |
| Fogueira (partículas) | [ ] | VFX |
| Plantação (fileiras) | [ ] | Mesh 3D instanciado |
| Poço | [ ] | Mesh 3D |
| Carroça | [ ] | Mesh 3D |
| Tecido / bandeira (tecido simulado) | [ ] | Mesh 3D / VFX |

### 3.7. Ruínas / Templo
| Asset | Status | Tipo |
|---|---|---|
| Altar | [ ] | Mesh 3D |
| Símbolo religioso | [ ] | Decal / Mesh |
| Colunas quebradas | [ ] | Mesh 3D |
| Vitral (material emissivo) | [ ] | Shader + Textura |
| Piso ritual | [ ] | Textura |
| Pedra ornamentada | [ ] | Textura + Mesh |

---

## 4. Backgrounds / Cenários de Fundo (Parallax / Skybox)

| Asset | Status | Tipo |
|---|---|---|
| Céu noturno | [ ] | Skybox / Panorama |
| Céu tempestuoso | [ ] | Skybox / Panorama |
| Céu dourado / divino | [ ] | Skybox / Panorama |
| Montanhas distantes | [ ] | Mesh 3D longe / Panorama |
| Floresta distante | [ ] | Mesh 3D longe / Panorama |
| Ruínas distantes | [ ] | Mesh 3D longe / Panorama |
| Cidade destruída distante | [ ] | Mesh 3D longe / Panorama |
| Mar ao fundo | [ ] | Skybox / Shader |
| Deserto ao fundo | [ ] | Skybox / Panorama |
| Ilhas flutuantes ao fundo | [ ] | Mesh 3D longe |

### 4.1. Ambientes Especiais
| Asset | Status | Tipo |
|---|---|---|
| Fundo do Éden | [ ] | Skybox / Cena especial |
| Fundo de confronto divino | [ ] | Skybox / Cena especial |
| Fundo de boss arena | [ ] | Skybox / Cena especial |
| Fundo de corrupção | [ ] | Skybox / Cena especial |
| Fundo de caverna | [ ] | Skybox / Cena especial |
| Fundo de templo | [ ] | Skybox / Cena especial |

---

## 5. Mapas / Cenas Completas (Níveis)

> Montagem final dos prefabs e materiais. **Ordem real dos capítulos `PENDENTE`**.

### 5.1. Protótipo Imediato (Vertical Slice)
| Cena | Status | Descrição |
|---|---|---|
| Cena teste de locomoção | [x] | `world_test.tscn` + `main.tscn` (já existe) |
| Cena teste de colisão | [ ] | Paredes, obstáculos, rampas |
| Cena teste de furtividade | [ ] | Anjo básico, cones de visão, esconderijos |
| Cena teste de objetos interativos | [ ] | Caixas, alavancas, esferas |
| Cena teste de transformação regional | [ ] | Duas regiões + esfera de troca |

### 5.2. Capítulo Inicial
| Cena | Status | Descrição |
|---|---|---|
| Árvore inicial | [ ] | Ponto de spawn, leão aparece |
| Trilha até aldeia | [ ] | Caminho linear, tutorial de movimento |
| Aldeia inicial | [ ] | NPCs, casa dos pais, área segura |
| Casa dos pais | [ ] | Interior, diálogo, fuga |
| Área de fuga | [ ] | Perseguição, primeiro checkpoint |
| Primeira região externa | [ ] | Exploração, primeiro anjo |
| Primeira área dominada por anjos | [ ] | Furtividade, patrulhas |
| Primeira arena / confronto | [ ] | Miniboss ou arcanjo 1 |
| Primeira área com esfera | [ ] | Transformação regional tutorial |
| Primeira área de restauração ambiental | [ ] | Plantar, restaurar, feedback visual |

### 5.3. Campanha Completa (Biomas / Capítulos)
| Região / Capítulo | Status | Bioma Associado |
|---|---|---|
| Mapa / região floresta | [ ] | Floresta restaurada ↔ corrompida |
| Mapa / região deserto | [ ] | Deserto ↔ oásis/floresta |
| Mapa / região oceano | [ ] | Costa ↔ oceano/ilhas |
| Mapa / região céu | [ ] | Ilhas flutuantes ↔ ruínas suspensas |
| Mapa / ruínas | [ ] | Templo/ruínas ↔ sagrado |
| Mapa / templo | [ ] | Arquitetura celestial |
| Mapa / aldeias | [ ] | Múltiplas (cada capítulo) |
| Mapa / arenas de arcanjo | [ ] | Uma por arcanjo principal |
| Mapa / encontro com Deus | [ ] | Éden / celestial |
| Mapa / Éden | [ ] | Final rota bondosa |
| Mapa / rota cruel | [ ] | Corrompido |
| Mapa / confronto com eu corrompido | [ ] | Arena final rota cruel |

---

## 6. Variações de Ambientes Transformados

> Cada região tem **pelo menos 2 estados** (ex.: floresta ↔ oceano). A esfera alterna **apenas a região**, não o mundo todo. Protagonista permanece na mesma posição.

| Transformação | Estado A | Estado B | Status |
|---|---|---|---|
| Floresta ↔ Oceano | Floresta restaurada | Oceano/costa | [ ] |
| Deserto ↔ Floresta | Deserto árido | Floresta/oásis | [ ] |
| Solo ↔ Céu/Ilhas | Terra/ruínas | Ilhas flutuantes | [ ] |
| Terra destruída ↔ Restaurada | Corrompida/cinza | Verde/viva | [ ] |
| Templo ↔ Sagrado | Ruína profanada | Templo celestial | [ ] |
| Aldeia ↔ Prisão | Aldeia oprimida | Gaiola/prisão | [ ] |

> **PENDENTE CRÍTICO (GDD §7):** o que ocorre se terreno desaparece sob o protagonista, como preservar posicionamento/colisões, objetos e inimigos durante trocas, como garantir acesso à esfera de retorno, diferenciar transformações reversíveis da restauração ambiental permanente.

---

## 7. Resumo por Tipo

| Tipo | Contagem Aproximada | Observação |
|---|---|---|
| Texturas de materiais (albedo/normal/roughness) | ~35 | Base para todos os biomas |
| Meshes 3D modulares (prefabs) | ~25 | Blocos construtivos de níveis |
| Props de bioma (árvores, rochas, etc.) | ~60 | Instanciados, variados |
| Shaders especiais (água, lava, piso sagrado) | ~10 | Otimizados para GPU integrada |
| VFX ambientais (névoa, poeira, fogo) | ~15 | Partículas leves |
| Backgrounds / Skyboxes | ~16 | Parallax, panoramas |
| Cenas completas (mapas) | ~20+ | Um por área/capítulo |
| Variações transformadas | ~6 pares | Por região com esfera |

---

## 8. Observações Finais

- **Não presumir TileMap 2D** — HERD usa meshes 3D com materiais pixelados. Tilesets = texturas + meshes modulares.
- **Sprites 2D** (personagens, VFX, UI) estão em `docs/09_SPRITE_CHECKLIST.md`.
- **Paletas de cores** por bioma em `docs/11_COLOR_PALETTES.md`.
- **Priorização de produção** ver `sprites.md` seção 20 e `04_ROADMAP.md` (TAREFA 008.1).
- **Tamanho de tiles/texturas, resolução, convenção de nomes:** `PENDENTE` — definir na TAREFA 008.1.
- **Pipeline:** Blender → glTF (meshes) / PNG (texturas) → Godot → Material (SpatialMaterial/ShaderMaterial) → MeshInstance3D / CSG / GridMap (se usado) → Cena modular.
