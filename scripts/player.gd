
extends CharacterBody2D
@onready var player_visual = $Sprite2D
signal health_changed(current_health, max_health)

@export var max_health: float = 100.0
var original_player_color: Color
var current_health: float
var damage_cooldown: float = 0.0

@export var dash_speed: float = 900.0
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 1.2


var is_dashing: bool = false
var dash_direction: Vector2 = Vector2.ZERO

var dash_time_left: float = 0.0
var dash_cooldown_left: float = 0.0
var is_dead: bool = false
var is_invulnerable: bool = false
@export var speed: float = 300.0
@export var bullet_scene: PackedScene
@export var fire_rate: float = 0.15
var base_speed: float
var base_fire_rate: float
var base_damage: float = 25.0
var current_damage: float = 25.0
@export var bullet_damage: float = 25.0
var can_shoot: bool = true
signal xp_changed(current_xp, required_xp, current_level)
signal level_up(new_level)

var player_level: int = 1
var current_xp: int = 0
var required_xp: int = 50
func _physics_process(_delta):
	if is_dead:
		return
	if dash_cooldown_left > 0:
		dash_cooldown_left -= _delta

	if Input.is_action_just_pressed("dash"):
		start_dash()

	
	if is_dashing:

		velocity = dash_direction * dash_speed

		dash_time_left -= _delta

		if dash_time_left <= 0:
			is_dashing = false
			is_invulnerable = false

	else:

	   
		var direction = Input.get_vector(
			"move_left",
			"move_right",
			"move_up",
            "move_down"
		)

		velocity = direction * speed

	move_and_slide()
	look_at(get_global_mouse_position())
	
	if Input.is_action_just_pressed("shoot"):
		shoot()
	damage_cooldown = maxf(0.0, damage_cooldown -_delta)
	update_dash_visual()

func shoot():
	if not can_shoot:
		return

	can_shoot = false

	var bullet = bullet_scene.instantiate()
	bullet.damage = bullet_damage
	

	bullet.global_position = global_position
	bullet.direction = (get_global_mouse_position() - global_position).normalized()

	get_tree().current_scene.add_child(bullet)

	await get_tree().create_timer(fire_rate).timeout
	can_shoot = true
	
	
func _ready():
	current_health = max_health
	base_speed = speed
	base_fire_rate = fire_rate

	OverkillManager.overkill_changed.connect(_on_overkill_changed)
	original_player_color = player_visual.modulate

func take_damage(amount: float):
	if damage_cooldown > 0:
		return
	if is_dead:
		return


	if is_invulnerable:
		return

	current_health -= amount
	current_health = max(current_health, 0)

	damage_cooldown = 0.5

	health_changed.emit(current_health, max_health)

	print("Player Health: ", current_health)

	if current_health <= 0:
		die()
		
	
func die():
	print("PLAYER DESTROYED")
	if is_dead:
		return

	is_dead = true

	velocity = Vector2.ZERO

	get_tree().call_group("game_manager", "game_over")
	queue_free()

func _on_overkill_changed(new_level: int):

	match new_level:

		0:
			current_damage = base_damage
			fire_rate = base_fire_rate
			speed = base_speed

		1:
			current_damage = base_damage * 1.5
			fire_rate = base_fire_rate * 0.85
			speed = base_speed

		2:
			current_damage = base_damage * 2.0
			fire_rate = base_fire_rate * 0.70
			speed = base_speed * 1.1

		3:
			current_damage = base_damage * 3.0
			fire_rate = base_fire_rate * 0.50
			speed = base_speed * 1.2

		4:
			current_damage = base_damage * 5.0
			fire_rate = base_fire_rate * 0.30
			speed = base_speed * 1.35


func start_dash():

	if is_dashing:
		return

	if dash_cooldown_left > 0:
		return

	var direction = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
        "move_down"
	)

	# If the player isn't moving, dash toward the mouse.
	if direction == Vector2.ZERO:
		direction = (get_global_mouse_position() - global_position).normalized()

	dash_direction = direction.normalized()

	is_dashing = true
	is_invulnerable = true

	dash_time_left = dash_duration
	dash_cooldown_left = dash_cooldown

func update_dash_visual():

	if is_dashing:
		player_visual.modulate = Color(0.2, 0.9, 1.0)
	else:
		player_visual.modulate = original_player_color
func gain_xp(amount: int):
	current_xp += amount

	while current_xp >= required_xp:
		current_xp -= required_xp

		player_level += 1

		required_xp = int(required_xp * 1.4)

		level_up.emit(player_level)

	xp_changed.emit(current_xp, required_xp, player_level)
	print("XP: ", current_xp, "/", required_xp)
	print("Player Level: ", player_level)

func apply_upgrade(upgrade_type: String):
	match upgrade_type:

		"damage":
			bullet_damage *= 1.25

		"fire_rate":
			fire_rate *= 0.8

		"speed":
			speed *= 1.15

		"health":
			max_health = int(max_health * 1.25)
			current_health = max_health

	print("Upgrade applied: ", upgrade_type)
