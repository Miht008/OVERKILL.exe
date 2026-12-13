
extends CharacterBody2D

signal health_changed(current_health, max_health)
@export var speed: float = 150.0
@export var max_health: float = 100.0
@export var contact_damage: float = 10.0
@export var enemy_color: Color = Color.RED
@export var enemy_radius: float = 16.0
@export var xp_orb_scene: PackedScene
@export var xp_drop_value: int = 10
var contact_cooldown: float = 0.0
var current_health: float
var player: Node2D
var is_dead: bool = false
func _ready():
	current_health = max_health
	add_to_group("enemies")
	queue_redraw()
	player = get_tree().get_first_node_in_group("player")
	


func _physics_process(delta):
	contact_cooldown = maxf(0.0,contact_cooldown - delta)

	if player == null or not is_instance_valid(player):
		return

	var direction = global_position.direction_to(
		player.global_position
	)

	velocity = direction * speed

	move_and_slide()

	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()

		if collider.is_in_group("player"):
			if contact_cooldown <= 0:
				collider.take_damage(contact_damage)
				contact_cooldown = 1.0
func take_damage(amount: float):
	current_health -= amount
	
	current_health = maxf(current_health, 0.0)

	print("Enemy HP: ", current_health)

	health_changed.emit(current_health, max_health)

	if current_health <= 0:
		OverkillManager.register_kill()
		die()
		queue_free()
func die():
	if is_dead:
		return

	is_dead = true
	if xp_orb_scene:
		var orb = xp_orb_scene.instantiate()

		orb.global_position = global_position
		orb.xp_value = xp_drop_value

		get_tree().current_scene.add_child(orb)
	queue_free()
