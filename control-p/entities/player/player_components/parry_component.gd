class_name ParryComponent
extends Node


@export var player: Player
@export var shooting_arm: ShootingArm
@export var parry_arm: Node3D


var anim: AnimationPlayer


func _ready() -> void:
	anim = parry_arm.find_child("AnimationPlayer")
	anim.animation_finished.connect(_on_animation_finished)
	parry_arm.hide()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("parry") and player.can_parry:
		parry_arm.show()
		anim.play(&"parry")
		shooting_arm.hide_arm()


func _on_animation_finished(_anim_name: StringName) -> void:
	parry_arm.hide()
	shooting_arm.show_arm()
