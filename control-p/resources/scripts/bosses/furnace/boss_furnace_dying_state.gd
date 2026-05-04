class_name BossFurnaceDyingState
extends BossState


func _enter(_enemy: BossBase) -> void:
	_enemy.animation_player.animation_finished.connect(_animation_finished.bind(_enemy))
	if _enemy.animation_player.has_animation(&"exploding"):
		_enemy.animation_player.play(&"exploding")
		_enemy.explosion_player.play_explosion()
	else:
		_enemy.change_state(&"dead")


func _exit(_enemy: BossBase) -> void:
	_enemy.animation_player.animation_finished.disconnect(_animation_finished.bind(_enemy))


func _animation_finished(_anim_name: StringName, _enemy: BossBase) -> void:
	if _anim_name == &"exploding":
		_enemy.change_state(&"dead")


