class_name UseComponent
extends Node


signal collided(collider: Node3D)
signal uncollided()
signal used(collider: Node3D)


@export_category("References")
@export var player: Player
@export var use_raycast: RayCast3D

var last_collided: bool = false


func _process(_delta: float) -> void:
	if use_raycast.is_colliding():
		var collider: Node3D = use_raycast.get_collider()
		if collider and collider.has_method("use"):
			if "interactable" in collider and not collider.interactable:
				return
			if not last_collided:
				collided.emit(collider)
			last_collided = true
	else:
		if last_collided:
			uncollided.emit()
		last_collided = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("use") and use_raycast.is_colliding():
		var collider: Node3D = use_raycast.get_collider()
		if collider and collider.has_method("use"):
			collider.use(player)
			used.emit(collider)
