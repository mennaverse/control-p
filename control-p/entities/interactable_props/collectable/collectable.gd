extends Area3D


const COLLECTED_STATE_KEY: String = "collected"


@export var collectable_name: String = "printer"


func _ready() -> void:
	for mesh in find_children("*", "MeshInstance3D"):
		if mesh is MeshInstance3D:
			mesh.transparency = 0.85
	
	body_entered.connect(_on_body_entered)

	if PlayerManager.has_entity_state(name) and PlayerManager.get_entity_state(name).get(COLLECTED_STATE_KEY, false):
		queue_free()


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("get_collectable"):
		body.get_collectable(collectable_name)
		PlayerManager.set_entity_state(name, {
			COLLECTED_STATE_KEY: true
		})
		queue_free()
