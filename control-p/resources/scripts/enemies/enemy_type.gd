class_name EnemyType
extends Resource


@export var name: StringName
@export var display_name: String = ""

@export_category("General")
@export var health: float = 25.0
@export var gravity: float = 10.0

@export_category("State Machine")
@export var detection_radius: float = 200.0
@export var initial_state: StringName = &"idle"
@export var state_scripts: Array[Script] = []

@export_category("Generation")
@export_group("FGD", "fgd_")
@export_multiline() var fgd_description: String
@export var fgd_models_sub_folder: String = "models/"
@export var fgd_rotation_offset: Vector3 = Vector3(0, 180, 0)
@export var fgd_class_properties: Dictionary[String, Variant] = {}
@export var fgd_class_property_descriptors: Dictionary[String, Variant] = {}

@export_group("Model", "model")
@export var model_scene: PackedScene
@export var model_position: Vector3 = Vector3.ZERO
@export var model_scale: Vector3 = Vector3(1.5, 1.5, 1.5)

@export_group("Bullets", "shot")
@export var shot_muzzle_positions: Array[Vector3] = []
@export var shot_effects: Array[StatusEffect] = []

@export var shape: Shape3D
