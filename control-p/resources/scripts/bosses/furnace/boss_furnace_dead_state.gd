class_name BossFurnaceDeadState
extends BossState


func _enter(_enemy: BossBase) -> void:
	_enemy.animation_player.animation_finished.connect(_animation_finished.bind(_enemy))
	if _enemy.animation_player.has_animation(&"dead"):
		_enemy.animation_player.play(&"dead")
	else:
		_enemy.enabled = false


func _exit(_enemy: BossBase) -> void:
	_enemy.animation_player.animation_finished.disconnect(_animation_finished.bind(_enemy))


func _animation_finished(_anim_name: StringName, _enemy: BossBase) -> void:
	if _anim_name == &"dead":
		_enemy.enabled = false
