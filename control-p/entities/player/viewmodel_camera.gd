extends Camera3D


@export var source_camera: Camera3D
@export var position_offset: Vector3 = Vector3.ZERO
@export var rotation_offset: Vector3 = Vector3.ZERO
@export var fov_offset: float = 0.0
@export var weapon_bob_amplitude := Vector2(0.12, 0.08)
@export var weapon_bob_speed := 12.0

var weapon_bob_time := 0.0


func _process(delta: float) -> void:
	weapon_bob_time = fmod(weapon_bob_time + delta * weapon_bob_speed, TAU)
	
	var offset := Vector3(
		sin(weapon_bob_time) * weapon_bob_amplitude.x,
		cos(weapon_bob_time) * weapon_bob_amplitude.y,
		0
	)
	
	global_position += global_transform.basis * offset
	fov = (source_camera.fov + fov_offset) * 0.95
