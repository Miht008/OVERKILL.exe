
extends CanvasLayer

@export var player_path: NodePath


@onready var health_label = $UI/PlayerStats/HealthContainer/HealthLabel
@onready var health_bar = $UI/PlayerStats/HealthContainer/HealthBar

@onready var level_label = $UI/XPContainer/LevelLabel
@onready var xp_label = $UI/XPContainer/XPLabel
@onready var xp_bar = $UI/XPContainer/XPBar


var player


func _ready():

	player = get_node(player_path)

	
	player.health_changed.connect(_on_health_changed)

	
	player.xp_changed.connect(_on_xp_changed)

	
	call_deferred("update_initial_stats")


func update_initial_stats():

	_on_health_changed(
		player.current_health,
		player.max_health
	)

	_on_xp_changed(
		player.current_xp,
		player.required_xp,
		player.player_level
	)


func _on_health_changed(current_health, max_health):

	health_bar.max_value = max_health
	health_bar.value = current_health

	health_label.text = "HEALTH: %d / %d" % [
		current_health,
		max_health
	]


func _on_xp_changed(current_xp, required_xp, current_level):

	xp_bar.max_value = required_xp
	xp_bar.value = current_xp

	level_label.text = "LEVEL %d" % current_level

	xp_label.text = "XP: %d / %d" % [
		current_xp,
		required_xp
	]
