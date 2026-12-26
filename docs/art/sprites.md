# HERD — CHECKLIST DE ASSETS VISUAIS
> Guia mestre de sprites, tilesets, objetos, mapas e paletas de cor  
> Status: planejamento inicial de produção visual  
> Uso: marcar o que já foi produzido e o que ainda falta

---

# 1. DIREÇÃO VISUAL GERAL

## Estilo base
- [ ] Pixel art detalhada
- [ ] Pixels menores
- [ ] Cenários 3D estilizados
- [ ] Personagens 2D em estilo “paper” / recorte
- [ ] Atmosfera de fantasia sombria
- [ ] Terror religioso
- [ ] Leitura visual clara para furtividade, exploração e combate ambiental
- [ ] Separação clara entre elementos interativos e decorativos

## Regras visuais gerais
- [ ] Sprites do protagonista com leitura forte da silhueta
- [ ] Inimigos reconhecíveis rapidamente
- [ ] Objetos interativos visualmente destacados
- [ ] Tilesets com boa leitura de colisão
- [ ] Efeitos de transformação regional bem distinguíveis
- [ ] Interface medieval/religiosa coerente com o mundo

---

# 2. PALETAS DE CORES SUGERIDAS

## 2.1. Paleta base do mundo
- [ ] Preto profundo — #0F0D12
- [ ] Cinza escuro — #1C1A22
- [ ] Cinza rochoso — #35313B
- [ ] Marfim envelhecido — #D8D1C3
- [ ] Branco queimado — #F2EDE3
- [ ] Vermelho seco — #7B2D2D
- [ ] Ouro envelhecido — #A98643
- [ ] Verde musgo — #4D5B42
- [ ] Azul petróleo — #2B4A57
- [ ] Roxo sombrio — #4A3A57

## 2.2. Aldeia humana / abrigo
- [ ] Terra seca — #7A5A42
- [ ] Madeira média — #8B6A4E
- [ ] Palha / tecido cru — #C8B287
- [ ] Cinza fumaça — #6B6661
- [ ] Verde gasto — #667055
- [ ] Laranja fraco de fogo — #C06A3D

## 2.3. Floresta restaurada
- [ ] Verde escuro — #2F5233
- [ ] Verde médio — #4C7A43
- [ ] Verde claro — #7EAA5A
- [ ] Marrom tronco — #6B4F34
- [ ] Azul água limpa — #4C8CA8
- [ ] Luz dourada — #D8B35A

## 2.4. Floresta corrompida / destruída
- [ ] Verde morto — #4C5A3C
- [ ] Marrom acinzentado — #5B4A43
- [ ] Cinza poeira — #7D7570
- [ ] Vermelho ferrugem — #8C4A3A
- [ ] Roxo apodrecido — #5D4963
- [ ] Névoa pálida — #B8B1AA

## 2.5. Deserto
- [ ] Areia clara — #D1B37A
- [ ] Areia média — #B98E58
- [ ] Rocha quente — #8A5E3A
- [ ] Sombra marrom — #5A3E2A
- [ ] Sol pálido — #E7D7A5
- [ ] Vermelho árido — #9B5940

## 2.6. Oceano / costa
- [ ] Azul profundo — #21465B
- [ ] Azul médio — #2F6C86
- [ ] Azul claro — #5E98B0
- [ ] Verde mar — #3D756A
- [ ] Areia úmida — #9A8265
- [ ] Espuma clara — #DCE8E8

## 2.7. Céu / ilhas flutuantes / região sagrada
- [ ] Azul celeste dessaturado — #7EA4B8
- [ ] Azul frio claro — #AFC8D8
- [ ] Branco luminoso — #F4F6F3
- [ ] Ouro sagrado — #D1B15A
- [ ] Pedra clara — #B9B8B2
- [ ] Lavanda leve — #A89FB7

## 2.8. Inferência divina / confronto religioso
- [ ] Branco forte — #F8F7F2
- [ ] Ouro brilhante — #D9B34C
- [ ] Azul sagrado — #4F6F9B
- [ ] Vermelho julgamento — #A33D3D
- [ ] Preto de contraste — #141217

## 2.9. Corrupção / protagonista corrompido
- [ ] Preto profundo — #09080D
- [ ] Vermelho sangue escuro — #6E1F28
- [ ] Roxo corrompido — #47233F
- [ ] Cinza morto — #686268
- [ ] Branco espectral — #D8D2D8

---

# 3. PADRÃO DE DIREÇÕES PARA SPRITES

## Estratégia recomendada
- [ ] Definir se o jogo usará 8 direções visuais completas
- [ ] Confirmar se direções da esquerda serão espelhadas
- [ ] Padronizar nomenclatura dos sprites

## Direções visuais
- [ ] Up
- [ ] Up-right
- [ ] Right
- [ ] Down-right
- [ ] Down
- [ ] Down-left (ou espelho)
- [ ] Left (ou espelho)
- [ ] Up-left (ou espelho)

---

# 4. PROTAGONISTA — SPRITES

## 4.1. Base do protagonista
- [ ] Sprite base frontal
- [ ] Sprite base costas
- [ ] Sprite base lateral
- [ ] Sprite base diagonal superior
- [ ] Sprite base diagonal inferior
- [ ] Variações coerentes para 8 direções

## 4.2. Idle
- [ ] Idle up
- [ ] Idle up-right
- [ ] Idle right
- [ ] Idle down-right
- [ ] Idle down
- [ ] Idle up-left / espelhado
- [ ] Idle left / espelhado
- [ ] Idle down-left / espelhado

## 4.3. Caminhada
- [ ] Walk up
- [ ] Walk up-right
- [ ] Walk right
- [ ] Walk down-right
- [ ] Walk down
- [ ] Walk up-left / espelhado
- [ ] Walk left / espelhado
- [ ] Walk down-left / espelhado

## 4.4. Corrida
- [ ] Run up
- [ ] Run up-right
- [ ] Run right
- [ ] Run down-right
- [ ] Run down
- [ ] Run up-left / espelhado
- [ ] Run left / espelhado
- [ ] Run down-left / espelhado

## 4.5. Agachado / furtividade
- [ ] Crouch idle up
- [ ] Crouch idle up-right
- [ ] Crouch idle right
- [ ] Crouch idle down-right
- [ ] Crouch idle down
- [ ] Crouch walk up
- [ ] Crouch walk up-right
- [ ] Crouch walk right
- [ ] Crouch walk down-right
- [ ] Crouch walk down

## 4.6. Esquiva
- [ ] Dodge up
- [ ] Dodge up-right
- [ ] Dodge right
- [ ] Dodge down-right
- [ ] Dodge down
- [ ] Dodge up-left / espelhado
- [ ] Dodge left / espelhado
- [ ] Dodge down-left / espelhado

## 4.7. Interações
- [ ] Empurrar objeto
- [ ] Puxar objeto
- [ ] Carregar objeto
- [ ] Arremessar objeto
- [ ] Interagir / usar esfera
- [ ] Interagir / alavanca / botão
- [ ] Coletar item
- [ ] Abrir baú / recipiente
- [ ] Escalar escada
- [ ] Descer escada
- [ ] Subir em caixa (`climb_box`) — confirmado (D-042)
- [ ] Empurrar inimigo (`shove`) — confirmado (D-039)
- [ ] Defesa / aparar (`defend`) — confirmado (D-039, rota pacifista)
- [ ] Contra-ataque curto (`counter`) — confirmado (D-039, rota pacifista)
- [ ] Atordoar (`stun`) — confirmado (D-038)
- [ ] Golpe de faca / matar (`attack_knife`) — confirmado (D-038/D-039, rota genocida)
- [ ] Agarrar-se / debater-se (`grabbed` / `struggle`) — confirmado (D-039, captura)
- [ ] Abrir/desenhar no caderno (`use_notebook`, save) — confirmado (D-040)
- [ ] Aplicar bandagem / curar (`use_bandage`) — confirmado (D-041)

## 4.8. Estados de impacto
- [ ] Hurt frontal
- [ ] Hurt costas
- [ ] Hurt lateral
- [ ] Queda / derrubado
- [ ] Levantar
- [ ] Morte
- [ ] Respawn / retorno de checkpoint

## 4.9. Estados narrativos opcionais
- [ ] Rezar / contemplar
- [ ] Fadiga / exaustão
- [ ] Segurar faca / arma narrativa
- [ ] Cutscene neutra
- [ ] Cutscene tristeza / luto

---

# 5. LEÃO — SPRITES

## Base
- [ ] Idle
- [ ] Andar
- [ ] Sentado
- [ ] Observando
- [ ] Rosnar
- [ ] Falar 1
- [ ] Falar 2
- [ ] Falar 3
- [ ] Aparição / materialização
- [ ] Desaparecimento

## Momentos especiais
- [ ] Expressão manipuladora
- [ ] Expressão agressiva
- [ ] Expressão “calma”
- [ ] Postura de confronto
- [ ] Animação para luta final

---

# 6. ANJOS COMUNS — SPRITES

## Base padrão de anjo comum
- [ ] Idle up
- [ ] Idle up-right
- [ ] Idle right
- [ ] Idle down-right
- [ ] Idle down
- [ ] Walk up
- [ ] Walk up-right
- [ ] Walk right
- [ ] Walk down-right
- [ ] Walk down
- [ ] Patrulha / alerta
- [ ] Suspeita
- [ ] Detecção
- [ ] Perseguição
- [ ] Ataque 1
- [ ] Ataque 2
- [ ] Atordoado (`stunned`) — confirmado (D-038)
- [ ] Agarrar / capturar (`grab`) — confirmado (D-039)
- [ ] Hurt
- [ ] Morte / queda
- [ ] Asa aberta
- [ ] Asa fechada

## Variações de anjos comuns
- [ ] Anjo soldado
- [ ] Anjo vigia
- [ ] Anjo executor
- [ ] Anjo corrompido
- [ ] Anjo aliado secreto aos humanos

---

# 7. ARCANJOS / CHEFES

## Estrutura por arcanjo
> Repetir para cada arcanjo principal

### Arcanjo 01
- [ ] Concept sprite base
- [ ] Idle
- [ ] Movimento
- [ ] Ataque fase 1
- [ ] Ataque fase 2
- [ ] Ataque especial
- [ ] Hurt
- [ ] Debilitado no chão
- [ ] Pose de misericórdia
- [ ] Pose de execução
- [ ] Transformação / transição de fase
- [ ] Retrato de diálogo
- [ ] Efeito visual próprio

### Arcanjo 02
- [ ] Concept sprite base
- [ ] Idle
- [ ] Movimento
- [ ] Ataque fase 1
- [ ] Ataque fase 2
- [ ] Ataque especial
- [ ] Hurt
- [ ] Debilitado no chão
- [ ] Pose de misericórdia
- [ ] Pose de execução
- [ ] Transformação / transição de fase
- [ ] Retrato de diálogo
- [ ] Efeito visual próprio

### Arcanjo 03
- [ ] Concept sprite base
- [ ] Idle
- [ ] Movimento
- [ ] Ataque fase 1
- [ ] Ataque fase 2
- [ ] Ataque especial
- [ ] Hurt
- [ ] Debilitado no chão
- [ ] Pose de misericórdia
- [ ] Pose de execução
- [ ] Transformação / transição de fase
- [ ] Retrato de diálogo
- [ ] Efeito visual próprio

### Arcanjo 04
- [ ] Concept sprite base
- [ ] Idle
- [ ] Movimento
- [ ] Ataque fase 1
- [ ] Ataque fase 2
- [ ] Ataque especial
- [ ] Hurt
- [ ] Debilitado no chão
- [ ] Pose de misericórdia
- [ ] Pose de execução
- [ ] Transformação / transição de fase
- [ ] Retrato de diálogo
- [ ] Efeito visual próprio

### Arcanjo 05
- [ ] Concept sprite base
- [ ] Idle
- [ ] Movimento
- [ ] Ataque fase 1
- [ ] Ataque fase 2
- [ ] Ataque especial
- [ ] Hurt
- [ ] Debilitado no chão
- [ ] Pose de misericórdia
- [ ] Pose de execução
- [ ] Transformação / transição de fase
- [ ] Retrato de diálogo
- [ ] Efeito visual próprio

---

# 8. DEUS / ENCONTRO FINAL

- [ ] Forma base
- [ ] Forma de combate
- [ ] Canalização de ataque
- [ ] Ataque 1
- [ ] Ataque 2
- [ ] Ataque de área
- [ ] Ataque celestial
- [ ] Interrupção do combate
- [ ] Pose de fala
- [ ] Retrato / ícone de diálogo
- [ ] Efeitos de luz sagrada
- [ ] Efeito de impacto divino

---

# 9. PROTAGONISTA CORROMPIDO

- [ ] Idle
- [ ] Walk
- [ ] Run
- [ ] Ataque 1
- [ ] Ataque 2
- [ ] Hurt
- [ ] Forma corrompida especial
- [ ] Morte / dissipação
- [ ] Retrato de diálogo / confronto

---

# 10. NPCS HUMANOS

## Tipos básicos
- [ ] Pai
- [ ] Mãe
- [ ] Amigo do início
- [ ] Criança aldeã
- [ ] Aldeão homem
- [ ] Aldeã mulher
- [ ] Ancião / líder
- [ ] Comerciante
- [ ] Ferido / doente
- [ ] Sobrevivente fugitivo
- [ ] Humano hostil
- [ ] Humano religioso / devoto
- [ ] Falso líder / antagonista secundário

## Animações mínimas por NPC importante
- [ ] Idle
- [ ] Walk
- [ ] Falar
- [ ] Reação emocional
- [ ] Sentado (quando necessário)
- [ ] Hurt / queda (quando necessário)

## Retratos de diálogo
- [ ] Protagonista
- [ ] Pai
- [ ] Mãe
- [ ] Amigo
- [ ] Leão
- [ ] Aldeão genérico
- [ ] Comerciante
- [ ] Arcanjos
- [ ] Deus
- [ ] Protagonista corrompido

---

# 11. OUTROS INIMIGOS / MINI-CHEFES

## Mini-chefes humanos / religiosos / monstruosos
- [ ] Mini-chefe 01
- [ ] Mini-chefe 02
- [ ] Mini-chefe 03
- [ ] Mini-chefe 04
- [ ] Mini-chefe 05

## Fauna / criaturas do ambiente
- [ ] Lobo / fera
- [ ] Corvo / ave
- [ ] Animal restaurado
- [ ] Criatura corrompida
- [ ] Inseto / praga
- [ ] Peixe / criatura aquática
- [ ] Ser aéreo / vigilante

---

# 12. ITENS E OBJETOS COLETÁVEIS

## Coletáveis gerais
- [ ] Moeda
- [ ] Fragmento sagrado
- [ ] Chave
- [ ] Documento
- [ ] Pergaminho
- [ ] Livro
- [ ] Carta
- [ ] Relíquia
- [ ] Item de missão
- [ ] Colecionável narrativo

## Cura / suporte
- [ ] Erva
- [ ] Fruto
- [ ] Água
- [ ] Bandagem — confirmado (D-041)
- [ ] Refeição simples

## Equipamentos / utilitários
- [ ] Faca
- [ ] Lanterna / tocha
- [ ] Ferramenta simples
- [ ] Objeto de puzzle
- [ ] Símbolo / amuleto

---

# 13. OBJETOS INTERATIVOS DE GAMEPLAY

- [ ] Caixa pequena
- [ ] Caixa média
- [ ] Caixa grande
- [ ] Barril
- [ ] Pedra arremessável
- [ ] Tronco arrastável
- [ ] Coluna derrubável
- [ ] Ponte quebrada / reparável
- [ ] Porta simples
- [ ] Portão
- [ ] Alavanca
- [ ] Botão de pressão
- [ ] Corrente / mecanismo
- [ ] Esfera de transformação
- [ ] Checkpoint
- [ ] Baú
- [ ] Mesa / bancada interativa
- [ ] Armadilha de espinhos
- [ ] Armadilha de queda
- [ ] Armadilha de fogo
- [ ] Armadilha de empurrão
- [ ] Ponto de esconderijo
- [ ] Arbusto para esconder
- [ ] Armário / estrutura de esconderijo
- [ ] Escada
- [ ] Elevador / plataforma
- [ ] Cristal / foco de energia
- [ ] Totem / altar

---

# 14. TILESSETS — BASE ESTRUTURAL

## 14.1. Solo
- [ ] Terra seca
- [ ] Terra escura
- [ ] Grama curta
- [ ] Grama alta
- [ ] Lama
- [ ] Areia
- [ ] Pedra natural
- [ ] Pedra cortada
- [ ] Piso sagrado
- [ ] Piso de ruína
- [ ] Madeira
- [ ] Tábuas quebradas

## 14.2. Bordas / transições
- [ ] Borda terra-grama
- [ ] Borda grama-pedra
- [ ] Borda areia-pedra
- [ ] Borda água-terra
- [ ] Borda lama-terra
- [ ] Borda ruína-solo
- [ ] Borda floresta-trilha

## 14.3. Paredes / estruturas
- [ ] Parede de pedra
- [ ] Parede de madeira
- [ ] Muro arruinado
- [ ] Parede de templo
- [ ] Parede celestial
- [ ] Rocha grande
- [ ] Penhasco
- [ ] Coluna
- [ ] Cerca
- [ ] Grades

## 14.4. Elementos de navegação
- [ ] Escada
- [ ] Rampa
- [ ] Ponte
- [ ] Plataforma
- [ ] Degrau
- [ ] Passarela
- [ ] Piso estreito
- [ ] Tile de abismo / vazio

## 14.5. Água / ambiente
- [ ] Água parada
- [ ] Água corrente
- [ ] Margem de água
- [ ] Cascata
- [ ] Espuma
- [ ] Poça
- [ ] Névoa de chão
- [ ] Fogo de chão
- [ ] Lava / energia hostil
- [ ] Vegetação rasteira

---

# 15. TILESSETS POR BIOMA

## Floresta
- [ ] Árvores
- [ ] Troncos
- [ ] Arbustos
- [ ] Flores
- [ ] Raízes
- [ ] Cogumelos
- [ ] folhas caídas
- [ ] pedras musgosas

## Floresta corrompida
- [ ] Árvores secas
- [ ] Raízes sombrias
- [ ] Vegetação morta
- [ ] Espinhos
- [ ] solo apodrecido
- [ ] névoa tóxica

## Deserto
- [ ] Duna
- [ ] Rocha seca
- [ ] Ossos
- [ ] Cacto / vegetação árida
- [ ] ruína soterrada
- [ ] poeira

## Oceano / costa
- [ ] Rocha costeira
- [ ] areia úmida
- [ ] água rasa
- [ ] água profunda
- [ ] coral / alga
- [ ] madeira velha

## Céu / ilhas flutuantes
- [ ] nuvem sólida
- [ ] pedra clara
- [ ] pilares sagrados
- [ ] vegetação celestial
- [ ] ruína suspensa
- [ ] brilho / partículas

## Aldeia humana
- [ ] parede de casa
- [ ] telhado
- [ ] janela
- [ ] porta
- [ ] cerca
- [ ] fogueira
- [ ] plantação
- [ ] poço
- [ ] carroça
- [ ] tecido / bandeira

## Ruínas / templo
- [ ] altar
- [ ] símbolo religioso
- [ ] colunas quebradas
- [ ] vitral
- [ ] piso ritual
- [ ] pedra ornamentada

---

# 16. BACKGROUNDS / CENÁRIOS DE FUNDO

## Parallax / fundos distantes
- [ ] Céu noturno
- [ ] Céu tempestuoso
- [ ] Céu dourado / divino
- [ ] Montanhas distantes
- [ ] floresta distante
- [ ] ruínas distantes
- [ ] cidade destruída distante
- [ ] mar ao fundo
- [ ] deserto ao fundo
- [ ] ilhas flutuantes ao fundo

## Ambientes especiais
- [ ] fundo do Éden
- [ ] fundo de confronto divino
- [ ] fundo de boss arena
- [ ] fundo de corrupção
- [ ] fundo de caverna
- [ ] fundo de templo

---

# 17. EFEITOS VISUAIS (VFX EM SPRITE)

## Efeitos do protagonista
- [ ] poeira de passo
- [ ] rastro de corrida
- [ ] rastro de esquiva
- [ ] impacto de dano
- [ ] interação com item
- [ ] brilho de checkpoint

## Efeitos de furtividade
- [ ] ícone de suspeita
- [ ] ícone de alerta
- [ ] ícone de detecção
- [ ] indicador de som
- [ ] indicador de esconderijo

## Efeitos de transformação regional
- [ ] ativação da esfera
- [ ] transição de ambiente
- [ ] brilho de troca
- [ ] partículas de restauração
- [ ] partículas de corrupção
- [ ] distorção visual

## Efeitos de combate ambiental
- [ ] explosão pequena
- [ ] queda de objeto
- [ ] quebra de madeira
- [ ] quebra de pedra
- [ ] fogo
- [ ] água espirrando
- [ ] espinhos surgindo

## Efeitos de anjos / sagrado
- [ ] brilho angelical
- [ ] golpe sagrado
- [ ] asas / pena
- [ ] luz de julgamento
- [ ] runa divina

## Efeitos sombrios / corrupção
- [ ] fumaça escura
- [ ] energia corrupta
- [ ] sangue estilizado
- [ ] dissolução
- [ ] rachadura sombria

---

# 18. INTERFACE (UI) — SPRITES / ELEMENTOS 2D

## HUD
- [ ] barra de vida
- [ ] ícone de vida
- [ ] ícone de item
- [ ] ícone de moeda / recurso
- [ ] ícone de cooldown de esquiva
- [ ] indicador de checkpoint
- [ ] indicador de interação
- [ ] indicador de furtividade

## Menus
- [ ] moldura de botão
- [ ] painel de menu
- [ ] cursor / seleção
- [ ] ícone salvar
- [ ] ícone carregar
- [ ] ícone configurações
- [ ] ícone sair

## Inventário / loja
- [ ] slot vazio
- [ ] slot selecionado
- [ ] fundo de item
- [ ] ícones de categorias
- [ ] moldura de tooltip

## Diálogos
- [ ] caixa de diálogo
- [ ] ponteiro / seta
- [ ] moldura de retrato
- [ ] balão especial do leão
- [ ] balão especial divino

## Caderno, codex, notificações e mochila (confirmados em 26/12/2026 — D-040/D-041/D-042)
- [ ] capa/página do caderno do protagonista
- [ ] página do capítulo atual "desenhado"
- [ ] animação de salvamento (caderno/desenho)
- [ ] aba/lista de anjos descobertos
- [ ] aba/lista de NPCs descobertos
- [ ] entrada bloqueada / não descoberta
- [ ] notificação de nova descoberta (canto superior direito)
- [ ] tela/ícone de mochila (inventário)
- [ ] ícone de bandagem / cura
- [ ] indicador de affordance de subir/puxar caixa

---

# 19. MAPAS E CENAS VISUAIS NECESSÁRIAS

## Protótipo imediato
- [ ] cena teste de locomoção
- [ ] cena teste de colisão
- [ ] cena teste de furtividade
- [ ] cena teste de objetos interativos
- [ ] cena teste de transformação regional

## Capítulo inicial
- [ ] árvore inicial
- [ ] trilha até aldeia
- [ ] aldeia inicial
- [ ] casa dos pais
- [ ] área de fuga
- [ ] primeira região externa
- [ ] primeira área dominada por anjos
- [ ] primeira arena / confronto
- [ ] primeira área com esfera
- [ ] primeira área de restauração ambiental

## Campanha completa
- [ ] mapa / região floresta
- [ ] mapa / região deserto
- [ ] mapa / região oceano
- [ ] mapa / região céu
- [ ] mapa / ruínas
- [ ] mapa / templo
- [ ] mapa / aldeias
- [ ] mapa / arenas de arcanjo
- [ ] mapa / encontro com Deus
- [ ] mapa / Éden
- [ ] mapa / rota cruel
- [ ] mapa / confronto com eu corrompido

---

# 20. PRIORIZAÇÃO DE PRODUÇÃO

## Prioridade A — essencial para o protótipo
- [ ] protagonista idle / walk / run / crouch / dodge
- [ ] câmera + leitura de 8 direções
- [ ] tiles básicos de chão / parede / obstáculos
- [ ] caixas / pedras / objetos interativos
- [ ] checkpoint
- [ ] esfera de transformação
- [ ] um inimigo anjo básico
- [ ] ícones de suspeita / alerta
- [ ] HUD mínima
- [ ] efeitos básicos

## Prioridade B — capítulo 1
- [ ] aldeões principais
- [ ] pai, mãe e amigo
- [ ] leão
- [ ] aldeia inicial
- [ ] tileset da primeira região
- [ ] anjo vigia e anjo soldado
- [ ] primeiro miniboss / primeiro arcanjo
- [ ] retratos de diálogo principais

## Prioridade C — produção ampliada
- [ ] todos os biomas
- [ ] todos os arcanjos
- [ ] Deus
- [ ] protagonista corrompido
- [ ] NPCs secundários
- [ ] colecionáveis completos
- [ ] VFX avançados
- [ ] backgrounds completos
- [ ] UI final completa

---

# 21. OBSERVAÇÕES FINAIS

- [ ] Confirmar tamanho padrão dos sprites
- [ ] Confirmar quantidade de frames por animação
- [ ] Confirmar se todos os personagens usarão 8 direções completas
- [ ] Confirmar quais sprites podem usar espelhamento
- [ ] Confirmar ordem real dos capítulos
- [ ] Confirmar biomas definitivos
- [ ] Confirmar lista final de inimigos
- [ ] Confirmar lista final de arcanjos
- [ ] Confirmar itens realmente jogáveis
- [ ] Confirmar elementos de UI final
