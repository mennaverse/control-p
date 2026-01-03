@tool
class_name IllusoryWall
extends StaticBody3D


signal broken


@export var can_break: bool = true
@export var hits_to_break: int = 1
@export var transparency_seconds: float = 1.0

var geometry: GeometryInstance3D


func _ready() -> void:
	for child in get_children():
		if child is GeometryInstance3D:
			child.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			geometry = child
			break


func use(_player: PlayerComponent) -> void:
	get_broken()


func shot(_bullet: Bullet) -> void:
	get_broken()


func get_broken() -> void:
	hits_to_break -= 1
	if hits_to_break > 0:
		return
	
	var tween: PropertyTweener = get_tree().create_tween().tween_property(
		geometry, "transparency", 1.0, transparency_seconds
	)
	
	for child in get_children():
		if child is CollisionShape3D:
			child.disabled = true
			break
	
	broken.emit()
	
	await tween.finished
	
	queue_free()
