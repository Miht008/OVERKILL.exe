
extends CanvasLayer

@export var player_path: NodePath

@onready var player = get_node(player_path)
@onready var level_label = $UI/VBoxContainer/LevelLabel
@onready var xp_bar = $UI/VBoxContainer/XPBar

func _ready():
	player.xp_changed.connect(_on_xp_changed)
	update_hud()

func update_hud():
	level_label.text = "LEVEL " + str(player.player_level)

	xp_bar.max_value = player.required_xp
	xp_bar.value = player.current_xp


func _on_xp_changed(current, required, level):
	level_label.text = "LEVEL " + str(level)

	xp_bar.max_value = required
	xp_bar.value = current
