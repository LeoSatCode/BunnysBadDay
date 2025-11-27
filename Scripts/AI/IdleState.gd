extends State
class_name IdleState

func enter():
	# --- A CORREÇÃO ---
	# Garante que o GPS esteja parado
	actor.navigation_agent.target_position = actor.global_position
	# -----------------
	
	actor.anim_sprite.play("snooze")
	actor.velocity = Vector2.ZERO
	actor.move_and_slide()