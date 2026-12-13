
extends CanvasLayer

@onready var player = get_tree().get_first_node_in_group("player")

@onready var panel = $LevelUpPanel
@onready var title = $LevelUpPanel/CenterContainer/VBoxContainer/Title
@onready var description = $LevelUpPanel/CenterContainer/VBoxContainer/Description

@onready var buttons = [
	$LevelUpPanel/CenterContainer/VBoxContainer/UpgradeButtons/UpgradeButton1,
	$LevelUpPanel/CenterContainer/VBoxContainer/UpgradeButtons/UpgradeButton2,
	$LevelUpPanel/CenterContainer/VBoxContainer/UpgradeButtons/UpgradeButton3
]

var upgrades = [
	{
		"name": "OVERCHARGE",
		"description": "Increase bullet damage by 25%.",
		"type": "damage"
	},
	{
		"name": "RAPID FIRE",
		"description": "Increase shooting speed by 20%.",
		"type": "fire_rate"
	},
	{
		"name": "LIGHTWEIGHT",
		"description": "Increase movement speed by 15%.",
		"type": "speed"
	},
	{
		"name": "REINFORCED CORE",
		"description": "Increase maximum health by 25%.",
		"type": "health"
	}
]


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS

	panel.hide()

	player.level_up.connect(_on_level_up)

	for i in range(buttons.size()):
		buttons[i].pressed.connect(_on_upgrade_selected.bind(i))


func _on_level_up(new_level):
	show_upgrades(new_level)


func show_upgrades(new_level):
	get_tree().paused = true

	panel.show()

	title.text = "LEVEL " + str(new_level)

	description.text = "CHOOSE YOUR UPGRADE"

	var available_upgrades = upgrades.duplicate()

	available_upgrades.shuffle()

	var choices = available_upgrades.slice(0, 3)

	for i in range(3):
		var upgrade = choices[i]

		buttons[i].text = upgrade["name"] + "\n" + upgrade["description"]

		buttons[i].set_meta("upgrade_type", upgrade["type"])


func _on_upgrade_selected(index):
	var upgrade_type = buttons[index].get_meta("upgrade_type")

	player.apply_upgrade(upgrade_type)

	panel.hide()

	get_tree().paused = false
