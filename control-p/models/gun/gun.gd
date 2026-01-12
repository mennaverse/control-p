extends Node3D


@export_category("References")
@export var player: CharacterBody3D
@export_category("Gun Bobbing")
@export var bob_enabled: bool = true
@export var bob_amplitude: Vector2 = Vector2(0.01, 0.02)
@export var bob_speed: float = 6.0
@export var bob_return_speed: float = 12.0

var bob_time := 0.0
var base_pos: Vector3


func _ready() -> void:
	base_pos = position


func _process(delta: float) -> void:
	var is_moving: bool = (
			Input.is_action_pressed("move_forward")
			or Input.is_action_pressed("move_back")
			or Input.is_action_pressed("move_left")
			or Input.is_action_pressed("move_right")
	) and player.is_on_floor()
	
	if is_moving:
		bob_time = fmod(bob_time + delta * bob_speed, TAU)
		
		var offset: Vector3 = Vector3(
			sin(bob_time) * bob_amplitude.x,
			abs(cos(bob_time)) * bob_amplitude.y,
			0
		)
		
		position = position.lerp(base_pos + offset, delta * bob_return_speed)
	else:
		bob_time = 0.0
		position = position.lerp(
			base_pos, delta * bob_return_speed
		)
