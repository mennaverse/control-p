extends Area3D


@export var launch_speed: float = 18.0
@export var direction: Marker3D

var jump_pad_audio: AudioReference


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	jump_pad_audio = AudioReferences.get_audio(
		AudioPath.ENVIRONMENT,
		AudioPath.JUMP_PAD
	)


func get_launch_direction() -> Vector3:
	return -direction.global_transform.basis.z.normalized()


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("get_thrown"):
		var normal: Vector3 = get_launch_direction()
		var dir: Vector3 = normal * launch_speed

		AudioManager.play_audio_3d(jump_pad_audio, global_position)
		
		body.get_thrown(dir)
		if body.has_method("restore_double_jump"):
			body.restore_double_jump()
