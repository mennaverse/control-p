extends Camera3D


@export var source_camera: Camera3D
@export var position_offset: Vector3 = Vector3.ZERO
@export var rotation_offset: Vector3 = Vector3.ZERO
@export var fov_offset: float = 0.0
@export var weapon_bob_amplitude := Vector2(0.12, 0.08)
@export var weapon_bob_speed := 12.0

var weapon_bob_time := 0.0
var _player: CharacterBody3D


func _ready() -> void:
	_player = get_tree().get_first_node_in_group(&"player") as CharacterBody3D


func _process(delta: float) -> void:
	if not source_camera:
		return
	
	var is_moving: bool = (
		_player
		and _player.is_on_floor()
		and _player.velocity.length() > 0.25
	)
	
	if is_moving:
		weapon_bob_time = fmod(weapon_bob_time + delta * weapon_bob_speed, TAU)
	else:
		weapon_bob_time = 0.0
	
	var bob_offset: Vector3 = Vector3(
		sin(weapon_bob_time) * weapon_bob_amplitude.x,
		cos(weapon_bob_time) * weapon_bob_amplitude.y,
		0
	)
	
	var t: Transform3D = source_camera.global_transform
	t.origin += t.basis * (position_offset + bob_offset)
	t.basis = t.basis * Basis.from_euler(rotation_offset)
	
	global_transform = t
	fov = source_camera.fov + fov_offset
