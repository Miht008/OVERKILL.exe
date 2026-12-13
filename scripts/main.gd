extends Node2D
func game_over():
	get_tree().paused = true

	$GameOverUI/Panel.visible = true
	$MusicPlayer.stop()
