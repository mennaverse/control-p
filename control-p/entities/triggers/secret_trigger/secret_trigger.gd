class_name SecretTrigger
extends Area3D


signal discovered


var already_discovered: bool = false


func _ready() -> void:
	add_to_group("not_explodable")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and not already_discovered:
		already_discovered = true
		discovered.emit()
