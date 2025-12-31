extends Node


func change_level(level: String) -> void:
	await Fader.fade_in()
	
	get_tree().change_scene_to_file("res://levels/" + level + ".tscn")
	
	Fader.fade_out()
