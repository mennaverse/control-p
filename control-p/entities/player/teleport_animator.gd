class_name TeleportAnimator
extends Node


@export var teleport_black_bar: Control
@export var teleport_particles: GPUParticles2D

var audio: AudioReference


func _ready() -> void:
	audio = AudioReferences.get_audio(
		AudioPath.ENVIRONMENT,
		AudioPath.TELEPORT_AB
	)


func animate() -> void:
	AudioManager.play_audio(audio)

	teleport_black_bar.visible = true
	var tween: Tween = create_tween()
	tween.tween_property(teleport_black_bar, "offset_transform_position_ratio:y", 1.0, 0.2).from(-1.0)

	teleport_particles.emitting = true
