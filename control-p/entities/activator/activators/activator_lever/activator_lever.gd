class_name ActivatorLever
extends Area3D


@export var target_names: String
@export var params: String
@export var one_shot: bool = true
@export var activator: Activator


func _ready() -> void:
	activator = Activator.spawn(self)


func use(player: Player = null) -> void:
	activator.use(player)
