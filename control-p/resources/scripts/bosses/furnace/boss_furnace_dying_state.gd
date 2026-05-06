class_name BossFurnaceDyingState
extends BossState


var explosion_finished: bool = false
var animation_finished: bool = false
var upgrade_spawned: bool = false
var _spawned_upgrade_cb: Callable
var _explosion_finished_cb: Callable
var _animation_finished_cb: Callable


func _enter(_enemy: BossBase) -> void:
	explosion_finished = false
	animation_finished = false
	upgrade_spawned = false

	_spawned_upgrade_cb = _on_explosion_spawned_upgrade.bind(_enemy)
	_explosion_finished_cb = _explosion_finished.bind(_enemy)
	_animation_finished_cb = _animation_finished.bind(_enemy)

	if not _enemy.explosion_player.spawned_upgrade.is_connected(_spawned_upgrade_cb):
		_enemy.explosion_player.spawned_upgrade.connect(_spawned_upgrade_cb)
	if not _enemy.explosion_player.explosion_finished.is_connected(_explosion_finished_cb):
		_enemy.explosion_player.explosion_finished.connect(_explosion_finished_cb)
	if not _enemy.animation_player.animation_finished.is_connected(_animation_finished_cb):
		_enemy.animation_player.animation_finished.connect(_animation_finished_cb)
	if _enemy.animation_player.has_animation(&"exploding"):
		_enemy.animation_player.play(&"exploding")
		_enemy.explosion_player.play_explosion()
	else:
		_enemy.change_state(&"dead")


func _exit(_enemy: BossBase) -> void:
	if _enemy.animation_player.animation_finished.is_connected(_animation_finished_cb):
		_enemy.animation_player.animation_finished.disconnect(_animation_finished_cb)
	if _enemy.explosion_player.explosion_finished.is_connected(_explosion_finished_cb):
		_enemy.explosion_player.explosion_finished.disconnect(_explosion_finished_cb)
	if _enemy.explosion_player.spawned_upgrade.is_connected(_spawned_upgrade_cb):
		_enemy.explosion_player.spawned_upgrade.disconnect(_spawned_upgrade_cb)


func _animation_finished(_anim_name: StringName, _enemy: BossBase) -> void:
	if _anim_name == &"exploding":
		animation_finished = true
		_enemy.enabled = false
		if explosion_finished and upgrade_spawned:
			_enemy.change_state(&"dead")


func _explosion_finished(_enemy: BossBase) -> void:
	explosion_finished = true
	if animation_finished and upgrade_spawned:
		_enemy.change_state(&"dead")


func _on_explosion_spawned_upgrade(spawn_position: Vector3, _enemy: BossBase) -> void:
	_enemy.spawn_upgrade(spawn_position)
	upgrade_spawned = true
