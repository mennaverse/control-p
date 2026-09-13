class_name BulletType
extends Resource


@export_category("Settings")
@export var type: StringName = &"normal"
@export var available: bool = false
@export var infinite_ammo: bool = false
@export var max_ammo_amount: int = 50
@export var default_ammo_amount: int = 50

@export_category("References")
@export var shooting_arm_model: PackedScene
@export var bullet_model: PackedScene

@export_category("Combat")
@export var damage_base: float = 7.0
@export var damage_multiplier: float = 1.0

var remaining_ammo: int
