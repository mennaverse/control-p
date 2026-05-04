class_name BossFurnaceAsleepState
extends BossState


func _enter(_enemy: BossBase) -> void:
	_enemy.animation_player.animation_finished.connect(_animation_finished.bind(_enemy))
	if _enemy.animation_player.has_animation(&"waking_up"):
		_enemy.animation_player.play(&"waking_up")
	else:
		_enemy.change_state(&"idle")


func _exit(_enemy: BossBase) -> void:
	_enemy.animation_player.animation_finished.disconnect(_animation_finished.bind(_enemy))


func _animation_finished(_anim_name: StringName, _enemy: BossBase) -> void:
	if _anim_name == &"waking_up":
		_enemy.change_state(&"idle")

