extends State
class_name InvestigateState

# A "mini-FSM" interna que você descreveu
enum {
	GOING_TO_NOISE,
	LOOKING_AROUND,
	RETURNING_HOME
}
var sub_state # Guarda o passo atual

# Timers
var time_looking_around = 0.0
var max_look_time = 2.0 # Tempo total "olhando pros lados"

var look_around_timer = 0.0
var look_around_interval = 0.5 # A cada 0.5s, ele "vira"

func enter():
	# 1. Inicia o primeiro passo: IR PARA O BARULHO
	sub_state = GOING_TO_NOISE
	
	# Pega o "alvo" (local do barulho) que o enemy.gd definiu
	actor.navigation_agent.target_position = actor.investigation_target
	
	# Toca a animação de corrida
	actor.anim_sprite.play("run")
	time_looking_around = 0.0
	look_around_timer = 0.0

func physics_process(delta):
	# A FSM interna roda baseada no "passo" atual
	match sub_state:
		
		# --- PASSO 1: INDO PARA O BARULHO ---
		GOING_TO_NOISE:
			# Lógica de GPS (a mesma do ChaseState)
			var current_position = actor.global_position
			var next_path_position = actor.navigation_agent.get_next_path_position()
			var direction = (next_path_position - current_position).normalized()
			
			actor.navigation_agent.set_velocity(direction * actor.SPEED)
			
			# Lógica de flip (baseado no caminho)
			if direction.x < 0:
				actor.anim_sprite.flip_h = true
			else:
				actor.anim_sprite.flip_h = false
			
			# Checamos se chegamos ao local do barulho
			if actor.navigation_agent.is_navigation_finished():
				# 2. Chegamos! Próximo passo: OLHAR EM VOLTA
				sub_state = LOOKING_AROUND
				actor.navigation_agent.set_velocity(Vector2.ZERO) # Para de andar
				actor.anim_sprite.play("snooze") # Fica em "idle" (ou "snooze")
		
		# --- PASSO 2: OLHANDO EM VOLTA ---
		LOOKING_AROUND:
			# Fica parado
			actor.navigation_agent.set_velocity(Vector2.ZERO)
			
			# "Olha para um lado e para o outro" (o flip_h)
			look_around_timer += delta
			if look_around_timer >= look_around_interval:
				actor.anim_sprite.flip_h = not actor.anim_sprite.flip_h
				look_around_timer = 0.0
			
			# Conta o tempo total que estamos "procurando"
			time_looking_around += delta
			if time_looking_around >= max_look_time:
				# 3. Tempo acabou! Próximo passo: VOLTAR PRA CASA
				sub_state = RETURNING_HOME
				actor.navigation_agent.target_position = actor.spawn_position
				actor.anim_sprite.play("run") # Começa a correr de volta
		
		# --- PASSO 3: VOLTANDO PRA CASA ---
		RETURNING_HOME:
			# Lógica de GPS (indo para 'spawn_position')
			var home_current_pos = actor.global_position
			var home_next_path = actor.navigation_agent.get_next_path_position()
			var home_direction = (home_next_path - home_current_pos).normalized()
			
			actor.navigation_agent.set_velocity(home_direction * actor.SPEED)
			
			# Lógica de flip
			if home_direction.x < 0:
				actor.anim_sprite.flip_h = true
			else:
				actor.anim_sprite.flip_h = false
			
			# Checamos se chegamos em casa
			if actor.navigation_agent.is_navigation_finished():
				# 4. Chegamos! Missão concluída.
				# VOLTA A DORMIR.
				actor.change_state(actor.idle_state)