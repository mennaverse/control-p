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
var last_blocked: bool = false


func _process(_delta: float) -> void:
	if use_raycast.is_colliding():
		var collider: Node3D = use_raycast.get_collider()
		if not collider or not collider.has_method("use"):
			return

		if collider.has_method("can_use") and not collider.can_use(player):
			_block(collider)
			return

		if last_blocked:
			last_blocked = false
			can_use = true

		if not last_collided:
			collided.emit(collider)
		last_collided = true
	else:
		if last_collided or last_blocked:
			can_use = true
			uncollided.emit()
		last_collided = false
		last_blocked = false


func _block(collider: Node3D) -> void:
	if last_blocked:
		return

	last_blocked = true
	can_use = false

	if last_collided:
		last_collided = false
		uncollided.emit()

	if not collider.has_method("why_cannot_use"):
		return

	var reason: String = collider.why_cannot_use(player)
	if not reason.is_empty():
		collided_cannot_use.emit(collider, reason)


func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("use") or not use_raycast.is_colliding():
		return

	var collider: Node3D = use_raycast.get_collider()
	if not collider or not collider.has_method("use"):
		return

	if collider.has_method("can_use") and not collider.can_use(player):
		return

	collider.use(player)
	used.emit(collider)
