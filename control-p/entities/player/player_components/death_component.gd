class_name DeathComponent
extends Node


@export var player: Player
@export var death_pcam: PhantomCamera3D
@export var shooting_arm: ShootingArm


func handle_death() -> void:
	var has_died_animation: bool = shooting_arm.anim.has_animation("died")

	PlayerManager.can_move = false

	if has_died_animation:
		shooting_arm.anim.animation_finished.connect(_on_death_animation_finished)
		shooting_arm.anim.play("died")

	death_pcam.priority = 200

	if has_died_animation:
		_on_death_animation_finished()



func _on_death_animation_finished() -> void:
	var ui: GameUI = player.game_ui
	# TODO: Implement UI updates for death.
