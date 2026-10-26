class_name EnemyFloty
extends Node3D


@export var animation_player: AnimationPlayer


func _ready() -> void:
	if animation_player and animation_player.has_animation(&"idle"):
		animation_player.play(&"idle")
