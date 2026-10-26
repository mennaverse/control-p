extends Node


@export var all_collectables: Dictionary[StringName, PackedScene] = {}
@export var acquired: Array[StringName] = []

var pickup_audio: AudioReference


func _ready() -> void:
	pickup_audio = AudioReferences.get_audio(
		AudioPath.PLAYER,
		AudioPath.PICKUP,
		AudioPath.COLLECTABLE
	)


func acquire(id: StringName) -> void:
	acquired.append(id)
	AudioManager.play_audio(pickup_audio)


func get_collectable(id: StringName) -> PackedScene:
	if id in acquired and all_collectables.has(id):
		return all_collectables[id]
	
	return null
