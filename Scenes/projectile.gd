extends CharacterBody2D

func _ready():
	# Adiciona o projétil ao grupo "projectiles"
	add_to_group("projectiles")

func _physics_process(_delta):
	# A variável 'velocity' deste nó já foi definida pelo script
	# do Player no momento em que ele foi criado.
	# move_and_slide() apenas usa essa velocidade para mover o projétil.
	move_and_slide()
