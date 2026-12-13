
extends Node

signal overkill_changed(new_level)

var overkill_level: int = 0
var kill_count: int = 0
var elapsed_time: float = 0.0

const KILLS_PER_LEVEL: int = 5
const SECONDS_PER_LEVEL: float = 20.0
const MAX_OVERKILL_LEVEL: int = 4


func _process(delta):
	elapsed_time += delta

	var kill_level = kill_count / KILLS_PER_LEVEL
	var time_level = int(elapsed_time / SECONDS_PER_LEVEL)

	var new_level = min(
		kill_level + time_level,
		MAX_OVERKILL_LEVEL
	)

	if new_level != overkill_level:
		overkill_level = new_level
		overkill_changed.emit(overkill_level)


func register_kill():
	kill_count += 1
