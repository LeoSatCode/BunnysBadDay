extends State
class_name ArmingState

func enter():
	# --- A CORREÇÃO ---
	# Puxa o "freio de mão" do GPS. Diz a ele para parar onde está.
	actor.navigation_agent.target_position = actor.global_position
	# -----------------
	
	actor.velocity = Vector2.ZERO
	actor.move_and_slide()
	actor.explosion_timer.start()

func process(_delta):
	# (O resto do seu script de piscar)
	var flash = fmod(Time.get_ticks_msec() / 100.0, 1.0) > 0.5
	if flash:
		actor.anim_sprite.modulate = Color(10.0, 0.0, 0.0) 
	else:
		actor.anim_sprite.modulate = Color(1.0, 1.0, 1.0)

func exit():
	actor.anim_sprite.modulate = Color(1.0, 1.0, 1.0)
