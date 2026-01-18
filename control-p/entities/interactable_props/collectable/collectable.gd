extends Area3D


@export var id: StringName


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("get_collectable"):
		body.get_collectable(id)
		queue_free()
