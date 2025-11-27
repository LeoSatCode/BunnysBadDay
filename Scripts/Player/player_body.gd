extends CharacterBody2D

const SPEED = 200
var health = 3 # A vida total do Pompom continua 3!

@onready var projectile_scene = preload("res://Scenes/projectile.tscn")
@onready var weapon_pivot = $WeaponPivot
@onready var weapon_sprite = $WeaponPivot/Pistol/WeaponSprite 
@onready var muzzle = $WeaponPivot/Pistol/Muzzle
@onready var camera = $Camera2D
@onready var camera_shake_timer = $CameraShakeTimer
var shake_intensity = 0.0
@onready var shot_sfx = $ShotSFX
@onready var anim_sprite = $AnimatedSprite2D

func _ready():
	add_to_group("player")
	print("Player entrou na cena com ", health, " de vida.")
	camera_shake_timer.timeout.connect(_on_camera_shake_timer_timeout)

func _physics_process(_delta):
	# ----- MOVIMENTAÇÃO -----
	var direction = Vector2.ZERO
	if Input.is_action_pressed("ui_right"):
		direction.x += 1
	if Input.is_action_pressed("ui_left"):
		direction.x -= 1
	if Input.is_action_pressed("ui_down"):
		direction.y += 1
	if Input.is_action_pressed("ui_up"):
		direction.y -= 1
	direction = direction.normalized()
	velocity = direction * SPEED
	move_and_slide()
	
	if shake_intensity > 0:
		camera.offset = Vector2(randf_range(-shake_intensity, shake_intensity), randf_range(-shake_intensity, shake_intensity))

	# --- LÓGICA DE ANIMAÇÃO E MIRA ---
	var mouse_position = get_global_mouse_position()
	weapon_pivot.look_at(mouse_position)
	var angle_to_mouse = rad_to_deg(global_position.angle_to_point(mouse_position))
	
	var is_moving = velocity.length_squared() > 0
	var anim_prefix = "idle-"
	if is_moving:
		anim_prefix = "run-"
	var anim_suffix = "right" 
	anim_sprite.flip_h = false 
	
	if angle_to_mouse > -22.5 and angle_to_mouse <= 22.5:
		anim_suffix = "right"
		anim_sprite.flip_h = false
	elif angle_to_mouse > 22.5 and angle_to_mouse <= 67.5:
		anim_suffix = "down-right"
		anim_sprite.flip_h = false
	elif angle_to_mouse > 67.5 and angle_to_mouse <= 112.5:
		anim_suffix = "down"
		anim_sprite.flip_h = false
	elif angle_to_mouse > 112.5 and angle_to_mouse <= 157.5:
		anim_suffix = "down-right" 
		anim_sprite.flip_h = true  
	elif angle_to_mouse > 157.5 or angle_to_mouse <= -157.5:
		anim_suffix = "right" 
		anim_sprite.flip_h = true  
	elif angle_to_mouse > -157.5 and angle_to_mouse <= -112.5:
		anim_suffix = "up-right" 
		anim_sprite.flip_h = true  
	elif angle_to_mouse > -112.5 and angle_to_mouse <= -67.5:
		anim_suffix = "up"
		anim_sprite.flip_h = false
	elif angle_to_mouse > -67.5 and angle_to_mouse <= -22.5:
		anim_suffix = "up-right"
		anim_sprite.flip_h = false
		
	anim_sprite.play(anim_prefix + anim_suffix)

	# LÓGICA DE FLIP DA ARMA
	if angle_to_mouse > 90 or angle_to_mouse < -90:
		weapon_sprite.flip_v = true
	else:
		weapon_sprite.flip_v = false
	
func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		shoot_projectile()

func shoot_projectile():
	shot_sfx.play()

	GlobalSignals.emit_signal("noise_made", global_position, 500.0)
	var projectile = projectile_scene.instantiate()
	get_tree().root.add_child(projectile)
	
	projectile.global_position = muzzle.global_position
	projectile.rotation = muzzle.global_rotation 
	
	var projectile_velocity = Vector2.RIGHT.rotated(muzzle.global_rotation) * 400
	projectile.velocity = projectile_velocity

# --- MUDANÇA PRINCIPAL AQUI ---
# A função agora "recebe" uma quantidade de dano
func take_damage(amount):
	if health <= 0:
		return 
	
	health -= amount # Subtrai a quantidade recebida
	
	start_camera_shake(5.0, 0.1) 
	print("AI! Player foi atingido! Vida restante: ", health)
	
	if health <= 0:
		print("GAME OVER")
		queue_free()
# -----------------------------
		
func start_camera_shake(intensity, duration):
	shake_intensity = intensity
	camera_shake_timer.wait_time = duration
	camera_shake_timer.start()

func _on_camera_shake_timer_timeout():
	shake_intensity = 0.0
	camera.offset = Vector2.ZERO
