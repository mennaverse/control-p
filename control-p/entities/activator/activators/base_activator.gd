extends CollisionObject3D


@export var targets: String
@export var params: String
@export var one_shot: bool = true
@export var activator: Activator


func _ready() -> void:
	activator.parse(targets, params, one_shot)
