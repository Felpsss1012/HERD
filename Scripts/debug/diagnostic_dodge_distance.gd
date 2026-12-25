// diagnostic_dodge_distance.gd
## Script de diagnóstico para medição da distancia da esquiva.
## 
## Este script mede a distancia efetiva percorrida pelo player durante a esquiva,
## comparando com o valor teorico.

extends Node
## Parametros configuraveis
@export var dodge_distance_theoretical: float = 3.0
@export var dodge_duration: float = 0.35
@export var dodge_acceleration: float = 100.0

## Resultados da medicao
var effective_distance: float = 0.0
var distance_error_percent: float = 0.0
var measurement_frames: int = 0

## Metodo para calcular distancia teorica com aceleracao
func calculate_theoretical_distance() -> float:
    var target_speed: float = dodge_distance_theoretical / dodge_duration
    var frames: int = int(round(dodge_duration * 60.0))  # A 60 FPS
    
    # Distancia com aceleracao constante
    # d = v_target * t - 0.5 * a * t^2 (se aceleracao limitasse tempo total)
    # Mas move_toward e acelera ate o alvo rapidamente
    
    var total_dist: float = 0.0
    var current_speed: float = 0.0
    
    for i in range(frames):
        var delta: float = 1.0 / 60.0
        var max_increment: float = dodge_acceleration * delta
        var speed_increment: float = min(max_increment, target_speed - current_speed)
        current_speed += speed_increment
        total_dist += current_speed * delta
    
    return total_dist
