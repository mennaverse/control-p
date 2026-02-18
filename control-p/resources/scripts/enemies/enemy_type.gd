class_name EnemyType
extends Resource


@export var name: StringName
@export var display_name: String = ""

@export_category("General")
@export var health: float = 25.0

@export_category("State Machine")
@export var detection_radius: float = 200.0
@export var initial_state: EnemyState
@export var states: Array[EnemyState] = []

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

@export_category("States")
@export_group("Shooting", "shooting")
@export var shooting_bullet_type: EnemyBulletType
@export var shooting_fire_all_at_once: bool = false
@export var shooting_follow_y: bool = false
@export var shooting_fire_rate: float = 1.0
@export var shooting_bullet_speed: float = 20.0
@export var shooting_bullet_lifetime: float = 5.0

@export_group("Idle", "idle")
@export var idle_condition_strategy: int = 0
@export var idle_timer_wait_secs: float = 3.0
@export var idle_timer_random_diff: float = 1.0

@export_group("Wandering", "wandering")
@export var wandering_wander_radius: float = 10.0
@export var wandering_speed: float = 7.0
