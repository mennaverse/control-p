@tool
class_name DieParticle
extends Node3D


const INITIAL_TRANSPARENCY: float = 0.95
const TRANSPARENCY_TWEEN_START: float = 0.1

@export_tool_button("Play Particles", "play") var btn_play_particles: Callable = play
@export_category("Particles")
@export var smoke_particles: GPUParticles3D
@export var outer_explosion_particles: GPUParticles3D
@export var inner_explosion_particles: GPUParticles3D

var is_playing: bool = false
var die_audio_reference: AudioReference


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	smoke_particles.finished.connect(_on_particles_finished)
	outer_explosion_particles.finished.connect(_on_particles_finished)
	inner_explosion_particles.finished.connect(_on_particles_finished)

	die_audio_reference = AudioReferences.get_audio(
		AudioPath.ENEMY,
		AudioPath.EXPLOSION,
	)


func play() -> void:
	outer_explosion_particles.transparency = INITIAL_TRANSPARENCY
	inner_explosion_particles.transparency = INITIAL_TRANSPARENCY

	smoke_particles.restart()
	outer_explosion_particles.restart()
	inner_explosion_particles.restart()
	is_playing = true

	if die_audio_reference:
		AudioManager.play_audio_3d(die_audio_reference, global_position)

	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(outer_explosion_particles, "transparency", 1.0, outer_explosion_particles.lifetime - TRANSPARENCY_TWEEN_START).set_delay(TRANSPARENCY_TWEEN_START)
	tween.tween_property(inner_explosion_particles, "transparency", 1.0, inner_explosion_particles.lifetime - TRANSPARENCY_TWEEN_START).set_delay(TRANSPARENCY_TWEEN_START)


func _on_particles_finished() -> void:
	is_playing = smoke_particles.is_emitting or outer_explosion_particles.is_emitting or inner_explosion_particles.is_emitting
	if not is_playing:
		queue_free()
