extends Area3D


@export var level_name_to_load: String


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		PlayerManager.can_move = false
		LevelManager.change_level(level_name_to_load)
