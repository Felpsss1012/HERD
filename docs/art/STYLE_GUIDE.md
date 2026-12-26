# Style Guide de Sprites — HERD

`CONFIRMADO` = já decidido no projeto. `PROPOSTO` = vale para rascunhos até o criador aprovar ou mudar.

## Estilo
- `CONFIRMADO`: pixel art detalhada, fantasia sombria, terror religioso, personagens como recortes de papel em cenário 3D, silhueta legível.

## Tamanhos (tela por frame, em px)
| Tipo | Tamanho | Status |
|---|---|---|
| Protagonista | 32×64 (igual ao protótipo atual, 1,2 m) | PROPOSTO |
| Humano adulto | 32×80 | PROPOSTO |
| Anjo comum | 48×96 | PROPOSTO |
| Leão | 64×48 | PROPOSTO |
| Arcanjo, Deus | 96×128 | PROPOSTO |
| Objeto pequeno / grande | 32×32 / 64×64 | PROPOSTO |
| Ícone | 16×16 | PROPOSTO |

Sprite maior que a tela por asas ou armas: pare e pergunte, não corte.

## Paleta fixa (PROPOSTA)
Vem de `docs/11_COLOR_PALETTES.md` (sugestões), mais tons de pele criados para os sprites.

| Uso | Sombra | Base | Luz |
|---|---|---|---|
| Contorno | | #0F0D12 | |
| Pele | #7A4A3C | #B07A60 | #D9AA86 |
| Cabelo, couro | #2A1C18 | #5A3E2A | #8A5E3A |
| Tecido cru | #7A5A42 | #9A8265 | #C8B287 |
| Pedra, metal | #35313B | #6B6661 | #B9B8B2 |
| Branco, penas | #B8B1AA | #D8D1C3 | #F2EDE3 |
| Ouro | #6B4F34 | #A98643 | #D9B34C |
| Sangue, alerta | #6E1F28 | #7B2D2D | #A33D3D |
| Corrupção | #47233F | #4A3A57 | #5D4963 |
| Frio | #1C1A22 | #2B4A57 | #4F6F9B |
| Vegetação | #2F5233 | #4D5B42 | #7EAA5A |

Cor nova só com aprovação.

## Contorno e sombreamento (PROPOSTO)
- Contorno externo de 1 px em #0F0D12. Dentro da forma, usar a sombra do próprio material.
- 3 tons por material, blocos chapados. Sem gradiente, sem antialias, sem dithering em personagens.
- Alfa só 0 ou 255. Sem sombra no chão desenhada no sprite.

## Luz (PROPOSTO)
- De cima e de frente, sem lado. Assim as direções espelhadas não invertem a luz.

## Direções
- `CONFIRMADO` (protagonista): desenhar `down`, `down-right`, `right`, `up-right`, `up`; o jogo espelha `down-left`, `left`, `up-left`. Não exportar as espelhadas.
- Detalhes assimétricos (faca, bolsa) trocam de lado no espelho. Manter pequenos ou pedir decisão.
- Outros personagens: espelhamento PENDENTE. Perguntar antes de desenhar.

## Pivô e escala no Godot
- Pivô: centro dos pés. Em 32×64, pés na última linha (y = 63), centro entre x = 15 e 16.
- `pixel_size = 0.01875` (32×64 = 0,6×1,2 m). Mesmo valor para todos os personagens.
- Protagonista: seguir o alinhamento de `Scenes/Player.tscn`. Nó com origem no chão: `offset.y` = metade da altura (conferir na cena de prévia).
- `texture_filter = Nearest` no próprio Sprite3D/AnimatedSprite3D. O filtro padrão do projeto é o de texturas 2D (canvas); não confie nele para sprites 3D.
- A câmera inclinada 35° achata um pouco o sprite em pé. Não compensar no desenho sem pedido.

## Animações (PROPOSTO)
| Animação | Frames | FPS | Loop |
|---|---|---|---|
| idle | 4 | 6 | sim |
| walk | 6 | 10 | sim |
| run | 6 | 12 | sim |
| crouch_idle | 4 | 4 | sim |
| crouch_walk | 6 | 8 | sim |
| dodge | 4 | 12 | não |
| attack | 6 | 12 | não |
| hurt | 2 | 8 | não |
| death | 6 | 8 | não |
| interações e demais | 4 | 8 | decidir caso a caso |

## Nomes e pastas
- Editável: `art_source/<personagem>/<personagem>_<direção>_<animação>_v001.pxo` (criar `art_source/.gdignore`).
- Export: mesmo nome em `.png`, na mesma pasta. Animação = tira horizontal.
- Base parada de 1 frame: animação `base`.
- Teste no Godot: `Assets/characters/_rascunhos/<personagem>/`.
- Aprovado: `Assets/characters/<personagem>/`.
- Animações no SpriteFrames seguem `<direção>-<animação>` (ex.: `down-idle`); conferir em `Scripts/player_visual.gd`.
- `Assets/player/` são protótipos: servem de noção de proporção e não são alterados.
