extends State
class_name ChaseState

func enter():
	actor.anim_sprite.play("run")

func physics_process(_delta):
	if not actor.player:
		actor.player = actor.get_tree().get_first_node_in_group("player")
		if not actor.player:
			actor.velocity = Vector2.ZERO 
			actor.move_and_slide()
			return 
	
	# --- A NOVA LÓGICA DE VISÃO ---
	
	# 1. Aponta o RayCast para o player
	#    Calcula a posição do player RELATIVA ao inimigo
	var player_local_pos = actor.to_local(actor.player.global_position)
	actor.los_raycast.target_position = player_local_pos
	
	# 2. Força o RayCast a checar a colisão AGORA
	actor.los_raycast.force_raycast_update()
	
	# 3. Checa se o RayCast bateu em algo
	if actor.los_raycast.is_colliding():
		# Se bateu, pega O QUE ele bateu
		var collider = actor.los_raycast.get_collider()
		
		# Se o que ele bateu NÃO FOR o player...
		if not collider.is_in_group("player"):
			# ...significa que bateu numa parede! PERDEMOS A VISÃO!
			# (Por enquanto, vamos só parar. No futuro, aqui entra o "INVESTIGAR")
			actor.velocity = Vector2.ZERO
			actor.move_and_slide()
			# (Eventualmente, mudaremos para: actor.change_state(actor.investigate_state))
			return # Para de executar a perseguição
	else:
		# Se o RayCast NÃO bateu em nada (player está no vácuo?)
		# ou bateu no player mas ele está longe demais
		actor.velocity = Vector2.ZERO
		actor.move_and_slide()
		return
	# -----------------------------
	
	# Se passamos pela checagem acima, significa que o RayCast
	# bateu no player e a visão está limpa. Hora de caçar!
	
	# 1. Define o destino do GPS
	actor.navigation_agent.target_position = actor.player.global_position
	
	# 2. Pega a posição ATUAL
	var current_position = actor.global_position
	
	# 3. Pega o "próximo ponto" no caminho
	var next_path_position = actor.navigation_agent.get_next_path_position()
	
	# 4. Calcula a direção para o "próximo ponto"
	var direction = (next_path_position - current_position).normalized()
	
	# 5. Define a velocidade segura
	actor.navigation_agent.set_velocity(direction * actor.SPEED)
	
	# Lógica de flip
	if actor.player.global_position.x < actor.global_position.x:
		actor.anim_sprite.flip_h = true
	else:
		actor.anim_sprite.flip_h = false
