extends Area3D


@export var launch_speed: float = 18.0
@export var direction: Marker3D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func get_launch_direction() -> Vector3:
	return -direction.global_transform.basis.z.normalized()


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("get_thrown"):
		var horizontal: Vector3 = Vector3(body.velocity.x, 0, body.velocity.z)
		var dir: Vector3 = horizontal
		dir += get_launch_direction() * launch_speed
		
		body.get_thrown(dir)
		if body.has_method("restore_double_jump"):
			body.restore_double_jump()
