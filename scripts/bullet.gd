
extends Area2D

@export var speed: float = 800.0
@export var damage: float = 25.0

var direction: Vector2 = Vector2.ZERO

func _physics_process(delta):
	var start_position = global_position
	var end_position = start_position + direction * speed * delta

	var query = PhysicsRayQueryParameters2D.create(
		start_position,
		end_position
	)

	query.collision_mask = collision_mask
	query.exclude = [self]

	var result = get_world_2d().direct_space_state.intersect_ray(query)

	if not result.is_empty():
		var body = result.collider

		if body.is_in_group("enemies"):
			body.take_damage(damage)

		queue_free()
		return

	global_position = end_position
