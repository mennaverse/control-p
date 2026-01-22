extends Node


var discovered_secrets: int = 0
var total_secrets: int = 0
var total_enemies: int = 0


func _ready() -> void:
	enter_level()


func change_level(level: String) -> void:
	await Fader.fade_in()
	
	get_tree().change_scene_to_file("res://levels/" + level + ".tscn")
	
	enter_level()
	
	Fader.fade_out()


func enter_level() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	
	var secrets: Array[Node] = get_tree().current_scene.find_children("*secret*", "Area3D")
	for secret in secrets:
		if secret is SecretTrigger:
			total_secrets += 1
			secret.discovered.connect(_on_secret_discovered)
	
	total_enemies = get_tree().get_node_count_in_group(&"enemies")
	
	PlayerManager.can_move = true


func _on_secret_discovered() -> void:
	discovered_secrets += 1
