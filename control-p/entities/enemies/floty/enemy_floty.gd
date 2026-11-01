class_name EnemyFloty
extends Node3D


@export_category("Properties")
@export var knockback_force: float = 8.0
@export var touch_damage: float = 5.0

@export_category("References")
@export var base: EnemyBase
@export var animation_player: AnimationPlayer
@export var knockback_player_area: Area3D
@export var flash_component: FlashComponent
@export var shake_component: ShakeComponent
@export var die_particle: DieParticle
@export var status_effect: StatusEffectComponent


func _ready() -> void:
	if animation_player and animation_player.has_animation(&"idle"):
		animation_player.play(&"idle")
