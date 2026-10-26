class_name ExplosionPlayer
extends Node3D


signal spawned_upgrade(spawn_position: Vector3)
signal explosion_finished()


@export var animation_player: AnimationPlayer
@export var bounce_player_area: Area3D

var explosion_audio: AudioReference


func _ready() -> void:
	animation_player.animation_finished.connect(_on_animation_finished)
	bounce_player_area.body_entered.connect(_on_bounce_player_area_body_entered)
	set_bounce_area_enabled(false)
	explosion_audio = AudioReferences.get_audio(
		AudioPath.BOSS,
		AudioPath.UPGRADE_SPAWNING_EXPLOSION
	)


func play_explosion(player: Player) -> void:
	if animation_player.has_animation(&"explosion"):
		animation_player.play(&"explosion")
		if player:
			player.shake_camera(0.8, 1.0, false)
		if explosion_audio:
			AudioManager.play_audio_3d(
				explosion_audio,
				global_position
			)
	else:
		push_warning("ExplosionPlayer is missing the 'explosion' animation.")


func spawn_upgrade() -> void:
	var parent: Node = get_parent()
	if not parent:
		push_warning("Cannot spawn upgrade without a parent node.")
		return

	if parent is Node3D:
		spawned_upgrade.emit(parent.global_position)


func _on_animation_finished(_anim_name: StringName) -> void:
	if _anim_name == &"explosion":
		explosion_finished.emit()


func _on_bounce_player_area_body_entered(body: Node) -> void:
	if body is Player:
		body.knockback_from(global_position, 10.0)


func set_bounce_area_enabled(enabled: bool) -> void:
	bounce_player_area.monitoring = enabled
