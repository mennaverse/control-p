class_name BossFurnaceDyingState
extends BossStateNode


var explosion_finished: bool = false
var animation_finished: bool = false
var upgrade_spawned: bool = false


func _enter_state() -> void:
	explosion_finished = false
	animation_finished = false
	upgrade_spawned = false
	if not boss.explosion_player.spawned_upgrade.is_connected(_on_explosion_spawned_upgrade):
		boss.explosion_player.spawned_upgrade.connect(_on_explosion_spawned_upgrade)
	if not boss.explosion_player.explosion_finished.is_connected(_on_explosion_finished):
		boss.explosion_player.explosion_finished.connect(_on_explosion_finished)
	if not boss.animation_player.animation_finished.is_connected(_on_animation_finished):
		boss.animation_player.animation_finished.connect(_on_animation_finished)
	if boss.animation_player.has_animation(&"exploding"):
		boss.animation_player.play(&"exploding")
		boss.explosion_player.play_explosion()
	else:
		boss.change_state(&"dead")


func _exit_state() -> void:
	if boss.animation_player.animation_finished.is_connected(_on_animation_finished):
		boss.animation_player.animation_finished.disconnect(_on_animation_finished)
	if boss.explosion_player.explosion_finished.is_connected(_on_explosion_finished):
		boss.explosion_player.explosion_finished.disconnect(_on_explosion_finished)
	if boss.explosion_player.spawned_upgrade.is_connected(_on_explosion_spawned_upgrade):
		boss.explosion_player.spawned_upgrade.disconnect(_on_explosion_spawned_upgrade)


func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"exploding":
		animation_finished = true
		boss.enabled = false
		if explosion_finished and upgrade_spawned:
			boss.change_state(&"dead")


func _on_explosion_finished() -> void:
	explosion_finished = true
	if animation_finished and upgrade_spawned:
		boss.change_state(&"dead")


func _on_explosion_spawned_upgrade(spawn_position: Vector3) -> void:
	boss.spawn_upgrade(spawn_position)
	upgrade_spawned = true
