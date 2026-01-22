class_name ActivatorLever
extends Area3D


@export var targets: String
@export var params: String
@export var one_shot: bool = true
@export var activator: Activator


func _ready() -> void:
	activator.parse(targets, params, one_shot)


func use(player: Player = null) -> void:
	activator.use(player)
