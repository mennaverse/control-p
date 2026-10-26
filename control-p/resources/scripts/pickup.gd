@abstract
class_name Pickup
extends Resource

@export_group("FGD", "fgd_")
@export_multiline() var fgd_description: String
@export var fgd_models_sub_folder: String = "models/"
@export var fgd_rotation_offset: Vector3 = Vector3(0, 180, 0)
@export var fgd_class_properties: Dictionary[String, Variant] = {}
@export var fgd_class_property_descriptors: Dictionary[String, Variant] = {}

@export_group("Model", "model")
@export var model_scene: PackedScene
@export var model_position: Vector3 = Vector3(0, -0.5, 0)
@export var model_scale: Vector3 = Vector3(2, 2, 2)
@export var out_file_name: String
@export var shape: Shape3D
@export var recoverable: bool = false
@export var recover_secs: float = 0.0


@abstract
func _on_spawn(_node: PickupBase) -> void


@abstract
func _on_disable(_node: PickupBase) -> void


@abstract
func _on_upgraded(_node: PickupBase, upgrade: Upgrade) -> void


@abstract
func _on_recover(_node: PickupBase) -> void


@abstract
func _can_pickup(player: Player) -> bool


@abstract
func _apply(player: Player) -> bool


@abstract
func _get_sound() -> AudioReference
