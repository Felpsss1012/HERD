// analytical_dodge_analysis.gd
## Analise matematica da distancia da esquiva
## Calcula a distancia efetiva teoricamente considerando move_toward.

extends SceneTree

func _init() -> void:
    print("=== ANALISE MATEMATICA DA ESQUIVA (TAREFA 010) ===")
    calculate_dodge_distance()
    quit()

func calculate_dodge_distance() -> void:
    # Parametros atuais do player.gd
    var dodge_distance: float = 3.0
    var dodge_duration: float = 0.35
    var dodge_acceleration: float = 100.0
    
    var target_speed: float = dodge_distance / dodge_duration
    var fps: int = 60
    var total_frames: int = int(round(dodge_duration * fps))
    var delta: float = 1.0 / fps
    
    var position: float = 0.0
    var velocity: float = 0.0
    
    print("Parametros de entrada:")
    print("  Distancia teorica alvo: %.4f u" % dodge_distance)
    print("  Duracao: %.4f s (%d frames a %d FPS)" % [dodge_duration, total_frames, fps])
    print("  Velocidade alvo (v = d/t): %.4f u/s" % target_speed)
    print("  Aceleracao (rate): %.1f u/s^2" % dodge_acceleration)
    print("")
    
    # Simula frame a frame como o motor de fisica e move_toward operam
    for frame in range(total_frames):
        var rate: float = dodge_acceleration
        var step: float = rate * delta
        
        # move_toward(velocity, target_speed, step)
        if velocity < target_speed:
            var velocity_diff: float = target_speed - velocity
            var velocity_step: float = min(step, velocity_diff)
            velocity += velocity_step
        
        # Integracao Euleriana simples (como move_and_slide aplica velocidade*delta)
        position += velocity * delta
    
    print("Resultados da simulacao:")
    print("  Distancia efetiva percorrida: %.6f u" % position)
    print("  Diferenca absoluta: %.6f u" % (position - dodge_distance))
    print("  Erro relativo: %.2f%%" % (abs(position - dodge_distance) / dodge_distance * 100.0))
    print("")
    
    # Calculo do ponto de equilibrio para atingir exatamente 3.0u
    # Se queremos d = 3.0, qual deveria ser a velocidade alvo (v_a) considerando a rampa de aceleracao?
    # d = d_rampa + d_constante
    # t_rampa = v_a / a
    # d_rampa = 0.5 * a * t_rampa^2 = 0.5 * v_a^2 / a
    # d_constante = v_a * (dodge_duration - t_rampa) = v_a * dodge_duration - v_a^2 / a
    # d_total = v_a * dodge_duration - 0.5 * v_a^2 / a
    # 0.5/a * v_a^2 - dodge_duration * v_a + d_alvo = 0
    
    var a = 0.5 / dodge_acceleration
    var b = -dodge_duration
    var c_val = dodge_distance
    var delta_bhaskara = b*b - 4*a*c_val
    
    if delta_bhaskara >= 0:
        var v_corrigida = (-b - sqrt(delta_bhaskara)) / (2*a)
        print("Sugestao de ajuste (para atingir exatamente 3.0u):")
        print("  Velocidade alvo corrigida: %.4f u/s (atualmente %.4f)" % [v_corrigida, target_speed])
        print("  Distancia virtual configurada (se v=d/t): %.4f u" % (v_corrigida * dodge_duration))
