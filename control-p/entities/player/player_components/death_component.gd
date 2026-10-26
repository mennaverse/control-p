class_name DeathComponent
extends Node


const DEATH_ANIMATION_NAME: String = "died"


@export var player: Player
@export var death_pcam: PhantomCamera3D
@export var shooting_arm: ShootingArm


func handle_death() -> void:
	PlayerManager.alive_changed.emit(false)
	var anim: AnimationPlayer = shooting_arm.anim
	var has_died_animation: bool = anim != null and anim.has_animation(DEATH_ANIMATION_NAME)

	PlayerManager.can_move = false

	if has_died_animation:
		anim.animation_finished.connect(_on_death_animation_finished, ConnectFlags.CONNECT_ONE_SHOT)
		anim.play(DEATH_ANIMATION_NAME)

	death_pcam.priority = 200

	if not has_died_animation:
		_on_death_animation_finished(DEATH_ANIMATION_NAME)



func _on_death_animation_finished(_anim_name: String) -> void:
	var ui: GameUI = player.game_ui
	ui.show_death_screen()
