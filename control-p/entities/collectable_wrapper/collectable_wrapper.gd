class_name CollectableWrapper
extends BoneAttachment3D


const VIEW_LAYER: int = 1 << 19


@export var model_wrapper: Node3D
@export var base_model: Node3D
@export var collectable: Collectable


func _ready() -> void:
	_set_view_layer()

	var anim: AnimationPlayer = model_wrapper.find_child("AnimationPlayer")

	if anim:
		if anim.has_animation(&"posing"):
			anim.play(&"posing")
		elif anim.has_animation(&"idle"):
			anim.play(&"idle")


func _set_view_layer() -> void:
	for child in find_children("*", "MeshInstance3D"):
		if child is MeshInstance3D:
			child.layers = VIEW_LAYER
