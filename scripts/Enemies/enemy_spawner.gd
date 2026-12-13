
extends Node2D

@export var chaser_scene: PackedScene
@export var runner_scene: PackedScene
@export var tank_scene: PackedScene

@export var base_spawn_interval: float = 2.0
@export var difficulty_interval: float = 30.0

@export var initial_max_enemies: int = 8
@export var maximum_enemy_limit: int = 40


var elapsed_time: float = 0.0
var spawn_timer: float = 0.0

var difficulty_level: int = 0

var player: Node2D


func _ready():
	randomize()

	player = get_tree().get_first_node_in_group("player")


func _process(delta):
	if player == null:
		player = get_tree().get_first_node_in_group("player")
		return

	elapsed_time += delta
	spawn_timer += delta

	var new_level = int(elapsed_time / difficulty_interval)

	if new_level > difficulty_level:
		difficulty_level = new_level
		print("DIFFICULTY LEVEL: ", difficulty_level)

	var current_interval = max(
		0.5,
		base_spawn_interval - difficulty_level * 0.15
	)

	if spawn_timer >= current_interval:
		spawn_timer = 0.0

		if get_tree().get_nodes_in_group("enemies").size() < get_max_enemies():
			spawn_enemy()


func get_max_enemies() -> int:
	return min(
		initial_max_enemies + difficulty_level * 2,
		maximum_enemy_limit
	)


func spawn_enemy():
	var enemy_scene = choose_enemy()

	if enemy_scene == null:
		return

	var enemy = enemy_scene.instantiate()

	
	var health_multiplier = 1.0 + difficulty_level * 0.15
	var speed_multiplier = 1.0 + difficulty_level * 0.05
	var damage_multiplier = 1.0 + difficulty_level * 0.10

	enemy.max_health *= health_multiplier
	enemy.speed *= speed_multiplier
	enemy.contact_damage *= damage_multiplier

	
	get_parent().add_child(enemy)

	
	var angle = randf() * TAU
	var distance = randf_range(450.0, 600.0)

	var spawn_offset = Vector2.RIGHT.rotated(angle) * distance

	enemy.global_position = player.global_position + spawn_offset


func choose_enemy() -> PackedScene:
	var roll = randf()

	
	if difficulty_level == 0:
		if roll < 0.70:
			return chaser_scene
		else:
			return runner_scene

	
	elif difficulty_level == 1:
		if roll < 0.50:
			return chaser_scene
		elif roll < 0.80:
			return runner_scene
		else:
			return tank_scene

	
	else:
		if roll < 0.40:
			return chaser_scene
		elif roll < 0.70:
			return runner_scene
		else:
			return tank_scene
