extends Area3D


@export var key_color: Color = Color.YELLOW
@export var key_name: String = ""
@export var base_material: StandardMaterial3D


func _ready() -> void:
	if PlayerManager.keys_collected.has(key_name):
		queue_free()
		return

	var meshes: Array[Node] = find_children("*mesh*", "MeshInstance3D")
	for mesh in meshes:
		if mesh is MeshInstance3D:
			var mat: StandardMaterial3D = base_material.duplicate()
			mat.albedo_color = key_color
			mesh.material_override = mat
	
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		body.get_key(key_name)
		# TODO: play sound
		queue_free()
