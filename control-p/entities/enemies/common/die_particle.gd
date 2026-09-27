class_name DieParticle
extends Node3D


@export var particles: GPUParticles3D


func _ready() -> void:
	particles.finished.connect(_on_particles_finished)


func play() -> void:
	particles.restart()


func _on_particles_finished() -> void:
	queue_free()
