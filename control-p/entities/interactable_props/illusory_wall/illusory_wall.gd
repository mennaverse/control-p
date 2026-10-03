@tool
class_name IllusoryWall
extends StaticBody3D


signal broken


const BROKEN_STATE_KEY: String = "broken"

@export var activatable: bool = false
@export var emitters: String = ""
@export var can_break: bool = true
@export var hits_to_break: int = 1
@export var transparency_seconds: float = 1.0

var geometry: GeometryInstance3D


func _func_godot_apply_properties(properties: Dictionary) -> void:
	var mesh_instances: Array[Node] = find_children("*", "MeshInstance3D")
	for mesh_instance in mesh_instances:
		if mesh_instance is MeshInstance3D:
			mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mesh_instance.gi_mode = GeometryInstance3D.GI_MODE_STATIC

	collision_layer = 1 << 3

	activatable = properties.get("activatable", false)
	if activatable:
		emitters = properties.get("emitters", "")
		var activator: BreakableActivator = BreakableActivator.spawn(self)
		activator.object = self
		activator._func_godot_apply_properties(properties)



func _ready() -> void:
	if Engine.is_editor_hint():
		return

	for child in get_children():
		if child is GeometryInstance3D:
			geometry = child
			break

	if PlayerManager.has_entity_state(name) and PlayerManager.get_entity_state(name).get(BROKEN_STATE_KEY, false):
		if geometry:
			geometry.transparency = 1.0
		for child in get_children():
			if child is CollisionShape3D:
				child.disabled = true
		queue_free()


func shot(_bullet: Node3D) -> void:
	get_broken()


func explode(_damage: int) -> void:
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
	
	PlayerManager.set_entity_state(name, {
		BROKEN_STATE_KEY: true
	})

	await tween.finished
	
	queue_free()
