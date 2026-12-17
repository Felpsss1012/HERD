# Spec Delta

## Purpose

Define a postura física de agachamento do protagonista, permitindo reduzir sua altura para atravessar vãos livres baixos com segurança, preservar os pés no solo e impedir o levantamento quando não houver espaço suficiente.

## ADDED Requirements

### Requirement: Redução física da altura

O sistema SHALL reduzir a altura física do colisor do protagonista enquanto a postura agachada estiver ativa, mantendo largura, profundidade e contato com o solo. Ao encerrar o agachamento com espaço livre, o colisor SHALL retornar à altura normal.

#### Scenario: Agachar em piso plano
- **WHEN** o protagonista agacha em um piso plano
- **THEN** a altura física do colisor diminui e a posição dos pés permanece na mesma altura do mundo

#### Scenario: Retornar à postura normal
- **WHEN** o protagonista encerra o agachamento havendo espaço vertical suficiente
- **THEN** a altura normal do colisor é restaurada sem deslocar os pés

### Requirement: Passagem sob vão livre baixo

O sistema SHALL permitir que o protagonista agachado atravesse um obstáculo cujo vão livre seja menor que a altura em pé e igual ou maior que a altura agachada. O mesmo obstáculo SHALL bloquear a passagem quando o protagonista estiver em pé.

#### Scenario: Passagem agachada
- **WHEN** o protagonista agachado se desloca sob um vão livre compatível com a altura agachada
- **THEN** ele atravessa o obstáculo sem ser desviado lateralmente, teletransportado ou sobreposto à geometria

#### Scenario: Bloqueio em pé
- **WHEN** o protagonista em pé tenta atravessar o mesmo vão livre
- **THEN** a colisão impede a passagem

### Requirement: Segurança vertical ao levantar

O sistema SHALL impedir que a transição para a postura em pé cause sobreposição, atravessamento de obstáculos ou deslocamento artificial quando não houver espaço vertical suficiente.

#### Scenario: Levantamento bloqueado por espaço insuficiente
- **WHEN** o protagonista agachado tenta assumir a postura em pé sob um obstáculo baixo
- **THEN** ele não atravessa o obstáculo, não sobrepõe o colisor à geometria e não sofre deslocamento artificial

#### Scenario: Retorno à postura normal com espaço
- **WHEN** o protagonista agachado está em local com espaço vertical suficiente e a postura em pé é solicitada
- **THEN** a altura normal é restaurada sem deslocar os pés

#### Scenario: Repetição rápida de entradas
- **WHEN** o comando de agachar é alternado rapidamente sob um obstáculo baixo
- **THEN** o protagonista não atravessa o obstáculo nem assume a postura em pé sem espaço

### Requirement: Movimento agachado, prioridade e rampas

O sistema SHALL manter a velocidade de deslocamento agachado em 2,0 unidades/s e a prioridade aprovada dos estados: esquiva > agachamento > corrida > caminhada > parado. O deslocamento agachado SHALL funcionar em rampas e desníveis caminháveis, preservando o contato com o solo.

#### Scenario: Velocidade agachada
- **WHEN** o protagonista se desloca agachado em piso plano
- **THEN** sua velocidade horizontal é de 2,0 unidades/s

#### Scenario: Agachar durante o movimento
- **WHEN** o protagonista agacha enquanto já está se movendo
- **THEN** ele continua se deslocando e passa a usar a velocidade agachada

#### Scenario: Rampa agachada
- **WHEN** o protagonista agachado sobe ou desce uma rampa caminhável
- **THEN** ele mantém contato com o solo e não sofre salto ou degrau vertical artificial

#### Scenario: Prioridade sobre corrida
- **WHEN** o protagonista se move com corrida e agachamento pressionados ao mesmo tempo
- **THEN** o estado resultante é agachamento, com a velocidade agachada

### Requirement: Independência entre instâncias

O sistema SHALL manter a postura física de cada instância do protagonista independente, sem que o agachamento de uma instância altere a postura ou o colisor de outra.

#### Scenario: Duas instâncias do protagonista
- **WHEN** uma instância agacha e outra permanece em pé
- **THEN** a segunda instância continua em pé com sua altura física inalterada

### Requirement: Agachamento não cria esquiva aérea

O agachamento SHALL NOT ampliar as condições de início da esquiva aprovadas na LOC-001. O sistema SHALL continuar rejeitando uma tentativa de esquiva no ar, inclusive durante uma queda em postura agachada.

#### Scenario: Esquiva no ar durante queda agachada
- **WHEN** o protagonista está no ar em postura agachada e tenta esquivar
- **THEN** a esquiva é rejeitada sem alterar temporizadores, recuperação ou cooldown
