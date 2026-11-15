class_name BoatPathNode
extends Node3D


@export var path_id: String = "boat_01"
@export var speed: float = 5.0
@export var order: int = 0


func _ready() -> void:
	top_level = true
