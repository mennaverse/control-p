extends Node


@export var all_collectables: Dictionary[StringName, Collectable] = {}
@export var acquired: Array[StringName] = []


func acquire(id: StringName) -> void:
	acquired.append(id)


func get_collectable(id: StringName) -> Collectable:
	if id in acquired:
		return all_collectables[id]
	
	return null
