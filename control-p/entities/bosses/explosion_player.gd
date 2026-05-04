class_name ExplosionPlayer
extends Node3D


@export var animation_player: AnimationPlayer


func play_explosion() -> void:
	if animation_player.has_animation(&"explosion"):
		animation_player.play(&"explosion")
