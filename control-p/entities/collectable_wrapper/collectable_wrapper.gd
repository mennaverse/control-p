class_name CollectableWrapper
extends BoneAttachment3D


const VIEW_LAYER: int = 1 << 19


@export var position_offset: Vector3 = Vector3.ZERO
@export var model_position_offset: Vector3 = Vector3.ZERO
@export var base_model: Node3D

var collectable: Collectable


func _ready() -> void:
	var model: Node3D = collectable.model_scene.instantiate()
	add_child(model)
	
	base_model.position = position_offset
	if model_position_offset != position_offset and model_position_offset != Vector3.ZERO:
		model.position = model_position_offset
	else:
		model.position = position_offset
	
	_set_view_layer(model)
	
	var anim: AnimationPlayer = model.find_child("AnimationPlayer")
	
	if anim:
		if anim.has_animation(&"posing"):
			anim.play(&"posing")
		elif anim.has_animation(&"idle"):
			anim.play(&"idle")


func _set_view_layer(model: Node3D) -> void:
	for child in find_children("*", "MeshInstance3D"):
		if child is MeshInstance3D:
			child.layers = VIEW_LAYER
	for child in model.find_children("*", "MeshInstance3D"):
		if child is MeshInstance3D:
			child.layers = VIEW_LAYER
