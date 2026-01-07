extends Area3D


@export var key_color: Color = Color.YELLOW
@export var key_name: String = ""
@export var base_material: StandardMaterial3D
@export var rotate_speed: float = 100.0


func _ready() -> void:
	var meshes: Array[Node] = find_children("*mesh*", "MeshInstance3D")
	for mesh in meshes:
		if mesh is MeshInstance3D:
			var mat: StandardMaterial3D = base_material.duplicate()
			mat.albedo_color = key_color
			mesh.material_override = mat
	
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if visible:
		rotate_y(-deg_to_rad(rotate_speed) * delta)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		if body.has_method("get_key"):
			body.get_key(key_name)
			# TODO: play sound
			queue_free()
