extends CharacterBody2D

const SPEED = 100
var health = 2
var is_dying = false
var player 
var investigation_target = Vector2.ZERO # Guarda o local do barulho
var last_known_player_position = Vector2.ZERO
var spawn_position = Vector2.ZERO

@onready var anim_sprite = $AnimatedSprite2D
@onready var navigation_agent = $NavigationAgent2D
@onready var hit_sfx = $HitSFX
@onready var blood_explosion_scene = preload("res://Scenes/blood_explosion.tscn")
@onready var explosion_timer = $ExplosionTimer
@onready var detonation_area = $DetonationArea
@onready var sight_area = $SightArea
@onready var hearing_area = $HearingArea
@onready var los_raycast = $LOS_Raycast


# A MÁQUINA DE ESTADOS (com o novo estado)
var current_state: State 
var idle_state = IdleState.new()
var wake_state = WakeState.new()
var chase_state = ChaseState.new()
var arming_state = ArmingState.new()
var investigate_state = InvestigateState.new() # <-- NOVO ESTADO

func _ready():
	add_to_group("enemies")
	
	spawn_position = global_position
	# "Dá" a cada estado uma referência de volta para este inimigo
	idle_state.actor = self
	wake_state.actor = self
	chase_state.actor = self
	arming_state.actor = self
	investigate_state.actor = self # <-- NOVO
	
	# --- MUDANÇA NOS SINAIS ---
	# 1. Visão (SightArea) agora chama uma função SÓ de visão
	sight_area.body_entered.connect(_on_sight_area_body_entered)
	
	# 2. A Audição (HearingArea) NÃO se conecta mais. Ela é inútil.
	# hearing_area.body_entered.disconnect(_on_sensed_player) # Desconecte no editor
	
	# 3. Conecta ao "Telefone Global" de Ruído
	GlobalSignals.noise_made.connect(_on_noise_heard)
	
	# (Sinais da bomba continuam iguais)
	detonation_area.body_entered.connect(_on_detonation_area_body_entered)
	explosion_timer.timeout.connect(_on_explosion_timer_timeout)
	
	# (Sinal da Hitbox continua igual)
	$Hitbox.body_entered.connect(_on_hitbox_body_entered)
	
	change_state(idle_state)

func change_state(new_state: State):
	# (Esta função está perfeita, sem mudanças)
	if current_state:
		current_state.exit()
	current_state = new_state
	if current_state: 
		current_state.enter()

func _process(delta):
	if current_state and not is_dying:
		current_state.process(delta)

func _physics_process(delta):
	# --- MUDANÇA IMPORTANTE: LÓGICA DE VISÃO ---
	# A Bolha agora "procura" pelo player ativamente se não estiver dormindo
	if current_state == chase_state or current_state == investigate_state:
		check_for_player_vision()
	# -------------------------------------------

	if current_state and not is_dying:
		current_state.physics_process(delta) 
	
	if navigation_agent.is_navigation_finished() == false:
		var safe_velocity = navigation_agent.get_velocity()
		velocity = safe_velocity 
		move_and_slide() 
	else:
		velocity = Vector2.ZERO
		move_and_slide()

# --- FUNÇÕES DE SINAL ATUALIZADAS ---

# 1. O NOVO "OUVIDO" (Chamado pelo GlobalSignals)
func _on_noise_heard(noise_position, noise_radius):
	# Se estivermos dormindo E o barulho for perto o bastante...
	var distance_to_noise = global_position.distance_to(noise_position)
	if current_state == idle_state and distance_to_noise < noise_radius:
		investigation_target = noise_position # Salva o local do barulho
		change_state(wake_state) # Acorda!
		# (O WakeState vai automaticamente para o InvestigateState)

# 2. A "VISÃO" (Chamada pelo SightArea)
func _on_sight_area_body_entered(body):
	# Se o player entrou no cone de visão...
	if body.is_in_group("player") and not is_dying:
		# ...checa se temos "Linha de Visão" (sem paredes)
		if has_line_of_sight(body):
			# SIM! VIMOS O PLAYER!
			# Cancela qualquer investigação. Mude para "Caçar" AGORA.
			change_state(chase_state)

# 3. A "BOMBA" (Sem mudanças)
func _on_detonation_area_body_entered(body):
	if body.is_in_group("player") and current_state == chase_state and not is_dying:
		change_state(arming_state) 

func _on_explosion_timer_timeout():
	if (current_state == arming_state or current_state == chase_state) and not is_dying:
		explode() 

# 4. A "HITBOX" (Sem mudanças)
func _on_hitbox_body_entered(body):
	if body.is_in_group("projectiles") and not is_dying:
		body.queue_free() 
		take_damage()     

# --- FUNÇÕES DE AÇÃO ---

# A NOVA FUNÇÃO DE "OLHAR" (Problema 2)
func has_line_of_sight(target_body):
	if not target_body:
		return false
		
	# Aponta o RayCast para o alvo
	var target_local_pos = to_local(target_body.global_position)
	los_raycast.target_position = target_local_pos
	los_raycast.force_raycast_update()
	
	# Se bateu em algo...
	if los_raycast.is_colliding():
		# ...retorna 'true' (temos visão) APENAS SE o que bateu for o alvo
		return los_raycast.get_collider() == target_body
	
	# Se não bateu em nada (???), retorna falso
	return false

# A NOVA FUNÇÃO DE "CHECAR VISÃO"
func check_for_player_vision():
	if not player:
		player = get_tree().get_first_node_in_group("player")
		if not player: return

	# Checa se temos linha de visão LIMPA
	if has_line_of_sight(player):
		# VIMOS O PLAYER!
		
		# 1. Atualiza a "memória de curto prazo"
		last_known_player_position = player.global_position 
		
		# 2. Se não estivermos já caçando ou armando, começa a caçar.
		if current_state != chase_state and current_state != arming_state:
			print("VISTO! MUDANDO PARA CHASE.")
			change_state(chase_state)
	else:
		# PERDEMOS A VISÃO!
		
		# Se estávamos ativamente CAÇANDO (CHASE)...
		if current_state == chase_state:
			print("PERDIDO! MUDANDO PARA INVESTIGATE.")
			# ...muda para INVESTIGAR a "última posição conhecida".
			investigation_target = last_known_player_position # <-- A MÁGICA
			change_state(investigate_state)
		
		# Se já estávamos em INVESTIGATE e não vimos nada, 
		# não fazemos nada. Deixamos o InvestigateState terminar o seu trabalho
		# (ir até o local do barulho e esperar 2 segundos).

func explode():
	# (Sua função explode() está perfeita, sem mudanças)
	is_dying = true
	change_state(null) 
	var explosion = blood_explosion_scene.instantiate()
	get_tree().root.add_child(explosion)
	explosion.global_position = global_position
	explosion.emitting = true
	player = get_tree().get_first_node_in_group("player")
	if player:
		player.start_camera_shake(15.0, 0.3)
	var bodies_in_radius = detonation_area.get_overlapping_bodies()
	for body_in_radius in bodies_in_radius:
		if body_in_radius.is_in_group("player"):
			body_in_radius.take_damage(3)

	GlobalSignals.emit_signal("enemy_died") # Avisa o LevelManager
	queue_free()

func take_damage(): 
	# (Sua função take_damage() está perfeita, sem mudanças)
	if is_dying: return
	health -= 1
	print("Inimigo foi atingido! Vida restante: ", health) 
	if health <= 0:
		is_dying = true
		explosion_timer.stop() 
		change_state(null) 
		player = get_tree().get_first_node_in_group("player")
		if player:
			player.start_camera_shake(10.0, 0.2)
		var death_explosion = blood_explosion_scene.instantiate()
		get_tree().root.add_child(death_explosion)
		death_explosion.global_position = global_position
		death_explosion.emitting = true 
		GlobalSignals.emit_signal("enemy_died") # Avisa o LevelManager
		queue_free()
	else:
		hit_sfx.play()
		if current_state == idle_state:
			change_state(wake_state)
