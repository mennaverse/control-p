class_name EnemyBulletType
extends Resource


@export var name: StringName = &"parryable"
@export var damage_rules: Array[BulletDamageRule] = []
@export var bullet_effects: Array[StatusEffectLogic] = []

@export_group("Bullet", "bullet")
@export var reflectable: bool = true
@export var speed: float = 20.0
@export var lifetime: float = 5.0

@export_group("Node3D Model", "model")
@export var model_scene: PackedScene
@export var model_scale: Vector3 = Vector3.ONE
