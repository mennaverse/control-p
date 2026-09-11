class_name BossFurnaceDyingState
extends BossStateNode


var explosion_finished: bool = false
var animation_finished: bool = false
var upgrade_spawned: bool = false
var _spawned_upgrade_cb: Callable
var _explosion_finished_cb: Callable
var _animation_finished_cb: Callable


func _enter_state() -> void:
	explosion_finished = false
	animation_finished = false
	upgrade_spawned = false
	_spawned_upgrade_cb = _on_explosion_spawned_upgrade
	_explosion_finished_cb = _explosion_finished
	_animation_finished_cb = _animation_finished
	if not boss.explosion_player.spawned_upgrade.is_connected(_spawned_upgrade_cb):
		boss.explosion_player.spawned_upgrade.connect(_spawned_upgrade_cb)
	if not boss.explosion_player.explosion_finished.is_connected(_explosion_finished_cb):
		boss.explosion_player.explosion_finished.connect(_explosion_finished_cb)
	if not boss.animation_player.animation_finished.is_connected(_animation_finished_cb):
		boss.animation_player.animation_finished.connect(_animation_finished_cb)
	if boss.animation_player.has_animation(&"exploding"):
		boss.animation_player.play(&"exploding")
		boss.explosion_player.play_explosion()
	else:
		boss.change_state(&"dead")


func _exit_state() -> void:
	if boss.animation_player.animation_finished.is_connected(_animation_finished_cb):
		boss.animation_player.animation_finished.disconnect(_animation_finished_cb)
	if boss.explosion_player.explosion_finished.is_connected(_explosion_finished_cb):
		boss.explosion_player.explosion_finished.disconnect(_explosion_finished_cb)
	if boss.explosion_player.spawned_upgrade.is_connected(_spawned_upgrade_cb):
		boss.explosion_player.spawned_upgrade.disconnect(_spawned_upgrade_cb)


func _animation_finished(anim_name: StringName) -> void:
	if anim_name == &"exploding":
		animation_finished = true
		boss.enabled = false
		if explosion_finished and upgrade_spawned:
			boss.change_state(&"dead")


func _explosion_finished() -> void:
	explosion_finished = true
	if animation_finished and upgrade_spawned:
		boss.change_state(&"dead")


func _on_explosion_spawned_upgrade(spawn_position: Vector3) -> void:
	boss.spawn_upgrade(spawn_position)
	upgrade_spawned = true
