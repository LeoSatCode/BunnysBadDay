extends State
class_name WakeState

func enter():
	# --- A CORREÇÃO (Linha 11 de antes) ---
	# Garante que o GPS esteja parado
	actor.navigation_agent.target_position = actor.global_position
	# -----------------

	actor.anim_sprite.play("wake")
	
	# actor.anim_sprite.animation_loop = false <-- ESTA LINHA FOI REMOVIDA (ESTAVA ERRADA)
	
	actor.anim_sprite.animation_finished.connect(_on_animation_finished)

func _on_animation_finished():
	actor.change_state(actor.chase_state)

func exit():
	if actor.anim_sprite.is_connected("animation_finished", _on_animation_finished):
		actor.anim_sprite.animation_finished.disconnect(_on_animation_finished)
