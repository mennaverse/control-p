class_name ActivatorLever
extends Area3D


@export var target_names: String
@export var params: String
@export var one_shot: bool = true
@export var activator: Activator

var anim: AnimationPlayer


func _ready() -> void:
	anim = find_child("*AnimationPlayer*", true, false)
	if anim and anim.has_animation("idle"):
		anim.play("idle")

	activator = Activator.spawn(self)


func use(player: Player = null) -> void:
	if not activator.use(player):
		return

	if anim and anim.has_animation("activation"):
		anim.play("activation")
