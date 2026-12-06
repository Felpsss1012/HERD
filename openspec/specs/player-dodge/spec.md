# player-dodge Specification

## Purpose

Define quando a esquiva do protagonista pode começar, garantindo que o início ocorra apenas com contato válido com o chão e preservando as restrições já confirmadas de cooldown, recuperação e ausência de invulnerabilidade.

## Requirements

### Requirement: Início da esquiva exige contato válido com o chão
O sistema SHALL permitir que uma nova esquiva comece somente quando o protagonista estiver em contato válido com o chão no momento da tentativa. O sistema MUST rejeitar a tentativa de iniciar esquiva quando o protagonista estiver no ar (queda, ausência de apoio válido ou situação equivalente sem contato de chão).

#### Scenario: Tentativa no chão parado
- **WHEN** o protagonista está parado em contato válido com o chão, a esquiva está disponível e o jogador solicita esquiva
- **THEN** a esquiva inicia normalmente

#### Scenario: Tentativa no chão em movimento
- **WHEN** o protagonista está caminhando ou correndo em contato válido com o chão, a esquiva está disponível e o jogador solicita esquiva
- **THEN** a esquiva inicia normalmente na direção válida de esquiva

#### Scenario: Tentativa durante queda
- **WHEN** o protagonista está no ar em queda e o jogador solicita esquiva
- **THEN** a esquiva não inicia

#### Scenario: Tentativa em rampa ou superfície inclinada válida
- **WHEN** o protagonista está apoiado em superfície inclinada válida reconhecida como contato de chão e a esquiva está disponível
- **THEN** a esquiva pode iniciar normalmente

#### Scenario: Tentativa no ar próximo a parede
- **WHEN** o protagonista está no ar próximo a uma parede, sem contato válido com o chão, e o jogador solicita esquiva
- **THEN** a esquiva não inicia

### Requirement: Tentativa rejeitada no ar não produz efeitos colaterais
O sistema MUST ignorar uma tentativa de esquiva rejeitada por ausência de contato com o chão sem alterar o estado de locomoção para esquiva, sem iniciar/reiniciar cooldown, sem alterar temporizadores existentes e sem alterar a velocidade vertical.

#### Scenario: Rejeição no ar preserva estado e cooldown
- **WHEN** o protagonista está no ar e o jogador solicita esquiva
- **THEN** o estado de esquiva não é ativado e nenhum cooldown novo ou reiniciado é aplicado

#### Scenario: Rejeição no ar preserva velocidade vertical
- **WHEN** o protagonista está no ar com velocidade vertical em queda e o jogador solicita esquiva
- **THEN** a tentativa rejeitada não altera a velocidade vertical daquele momento

#### Scenario: Espaço mantido durante queda não cria esquiva automática
- **WHEN** o jogador mantém a entrada de esquiva pressionada enquanto o protagonista está no ar e depois aterrissa
- **THEN** nenhuma esquiva inicia automaticamente apenas por causa da entrada mantida

#### Scenario: Repetição de tentativas no ar não enfileira esquiva
- **WHEN** o jogador pressiona repetidamente a entrada de esquiva enquanto o protagonista está no ar
- **THEN** nenhuma tentativa rejeitada é armazenada para execução automática após aterrissagem

### Requirement: Aterrissagem respeita disponibilidade real da esquiva
O sistema SHALL avaliar a disponibilidade da esquiva após a aterrissagem pelas mesmas regras já confirmadas (contato com o chão e ausência de fase ativa/recuperação/cooldown).

#### Scenario: Aterrissagem com cooldown encerrado
- **WHEN** o protagonista aterrissa, o cooldown já terminou e o jogador solicita esquiva
- **THEN** a esquiva pode iniciar

#### Scenario: Aterrissagem com cooldown ainda ativo
- **WHEN** o protagonista aterrissa enquanto o cooldown da esquiva ainda está ativo e o jogador solicita esquiva
- **THEN** a esquiva permanece bloqueada até o término do cooldown

### Requirement: Continuidade de esquiva iniciada legitimamente (Caso H — Alternativa A aprovada)
O sistema SHALL manter a esquiva já iniciada legitimamente no chão até o término normal da fase ativa quando o protagonista perder contato com o chão ao atravessar uma borda, aplicando as regras normais de movimento vertical/gravidade já existentes. O sistema MUST NOT cancelar automaticamente a esquiva ativa por perda de contato com o chão. O sistema MUST NOT permitir uma nova esquiva enquanto o protagonista estiver no ar.

#### Scenario: Esquiva iniciada no chão atravessa borda de plataforma
- **WHEN** o protagonista inicia uma esquiva válida no chão e, durante a fase ativa, atravessa a borda de uma plataforma perdendo contato com o chão
- **THEN** a esquiva continua até o término normal da fase ativa, a gravidade continua sendo aplicada normalmente, a recuperação ocorre normalmente e o cooldown mantém suas regras sem permitir nova esquiva no ar

### Requirement: Disponibilidade observável da esquiva permanece coerente
O sistema SHALL expor a disponibilidade da esquiva de forma coerente com a regra de início, incluindo o bloqueio por ausência de contato com o chão.

#### Scenario: Diagnóstico indica indisponibilidade no ar
- **WHEN** o protagonista está no ar sem contato válido com o chão
- **THEN** a indicação de disponibilidade de esquiva mostra que a esquiva não está disponível

#### Scenario: Diagnóstico indica disponibilidade no chão sem bloqueios
- **WHEN** o protagonista está em contato válido com o chão e não há fase ativa, recuperação ou cooldown pendente
- **THEN** a indicação de disponibilidade de esquiva mostra que a esquiva está disponível
