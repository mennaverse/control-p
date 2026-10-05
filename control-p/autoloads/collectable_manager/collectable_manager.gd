extends Node


@export var all_collectables: Dictionary[StringName, PackedScene] = {}
@export var acquired: Array[StringName] = []


func acquire(id: StringName) -> void:
	acquired.append(id)


func get_collectable(id: StringName) -> PackedScene:
	if id in acquired and all_collectables.has(id):
		return all_collectables[id]
	
	return null
