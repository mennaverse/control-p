extends Node


@export var all_collectables: Dictionary[StringName, Collectable] = {}
@export var acquired: Array[StringName] = []


func acquire(id: StringName) -> void:
	acquired.append(id)
