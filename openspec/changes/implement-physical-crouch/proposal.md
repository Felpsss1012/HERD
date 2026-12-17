# Proposal

## Why

A LOC-002 já reduz a velocidade de deslocamento para 2,0 unidades/s, mas o colisor do protagonista permanece com 1,2 m de altura. Por isso, o estado CROUCH ainda é apenas lógico/visual e não permite atravessar espaços com pé-direito baixo, o que impede o uso consistente do agachamento em furtividade, exploração e level design.

Esta alteração propõe a redução física real da altura durante o agachamento, preservando a posição dos pés, a segurança da colisão e as regras já aprovadas de locomoção, esquiva e rampas.

## What Changes

- Introduzir uma postura física de agachamento com colisor de altura reduzida, mantendo a mesma largura e profundidade.
- Preservar a posição dos pés e o contato com o solo durante a transição entre posturas.
- Permitir a passagem sob obstáculos cujo vão livre comporte apenas a postura agachada.
- Impedir que o mesmo obstáculo seja atravessado em pé.
- Impedir o retorno à postura normal quando não houver espaço vertical suficiente, evitando sobreposição, atravessamento ou deslocamento artificial.
- Manter a velocidade de agachamento em 2,0 unidades/s e a prioridade existente dos estados: esquiva > agachamento > corrida > caminhada > parado.
- Preservar o funcionamento em rampas e desníveis válidos, bem como as regras da LOC-001, LOC-003 e LOC-004.
- Adicionar dados observáveis de postura física e altura ao painel de diagnóstico F3.
- Estender minimamente a arena de locomoção existente com um obstáculo de vão livre baixo para os testes comportamentais.
- Registrar como pendentes de aprovação as decisões A–H apresentadas em `design.md`; a implementação não deve começar antes da revisão dessas decisões.

## Capabilities

### New Capabilities

- `player-crouch`: postura física de agachamento, redução de altura, preservação dos pés, verificação de espaço para levantar, passagem sob obstáculos baixos e interações seguras com locomoção, rampas e esquiva.

### Modified Capabilities

- Nenhuma. A especificação `player-dodge` permanece inalterada; as regras de início no chão, recuperação, cooldown, Caso H e ausência de invulnerabilidade continuam válidas.

## Impact

- `Scripts/player.gd`: estado físico de agachamento, seleção de colisor, verificação de espaço e integração com o movimento existente.
- `Scenes/Player.tscn`: recursos de colisor para as posturas normal e agachada, preservando o nó `CollisionShape3D` e o colisor em pé exigidos pelos validadores.
- `Scripts/debug/debug_overlay.gd`: exposição de altura e postura física no painel F3.
- `Scenes/debug/locomotion_test_arena.tscn`: obstáculo mínimo com vão livre baixo.
- `tests/gut/`: novos testes comportamentais; os quatro validadores existentes e os cinco testes GUT atuais devem ser preservados.
- Sem alteração de velocidades, gravidade, recuperação, cooldown, sistema visual, renderizador, `project.godot` ou entradas.
- Sem pulo, escalada, stamina, invulnerabilidade ou LOC-002 além da altura física.
