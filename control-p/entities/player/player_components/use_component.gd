class_name UseComponent
extends Node


signal collided(collider: Node3D)
signal collided_cannot_use(collider: Node3D, reason: String)
signal uncollided()
signal used(collider: Node3D)


@export_category("References")
@export var player: Player
@export var use_raycast: RayCast3D

var can_use: bool = true
var last_collided: bool = false


func _process(_delta: float) -> void:
	if use_raycast.is_colliding():
		var collider: Node3D = use_raycast.get_collider()
		if collider and collider.has_method("can_use"):
			if not collider.can_use(player):
				if collider.has_method("why_cannot_use"):
					var reason: String = collider.why_cannot_use(player)
					if not reason.is_empty() and not last_collided:
						can_use = false
						collided_cannot_use.emit(collider, reason)
						last_collided = true
				return
			if not last_collided:
				collided.emit(collider)
			last_collided = true
	else:
		if last_collided:
			can_use = true
			uncollided.emit()
		last_collided = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("use") and use_raycast.is_colliding():
		var collider: Node3D = use_raycast.get_collider()
		if collider and collider.has_method("use"):
			collider.use(player)
			used.emit(collider)
