
extends Area2D

@export var xp_value: int = 10

var collected: bool = false

func _ready():
	queue_redraw()
	body_entered.connect(_on_body_entered)

func _draw():
	draw_circle(Vector2.ZERO, 9, Color(0.1, 0.8, 1.0))
	draw_circle(Vector2.ZERO, 4, Color.WHITE)

func _on_body_entered(body):
	if collected:
		return

	if body.is_in_group("player"):
		collected = true

		if body.has_method("gain_xp"):
			body.gain_xp(xp_value)

		queue_free()
