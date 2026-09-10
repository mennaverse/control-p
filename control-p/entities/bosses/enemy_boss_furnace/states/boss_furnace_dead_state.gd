class_name BossFurnaceDeadState
extends BossStateNode


var _animation_finished_cb: Callable


func _enter_state() -> void:
	_animation_finished_cb = _animation_finished
	boss.animation_player.animation_finished.connect(_animation_finished_cb)
	if boss.animation_player.has_animation(&"dead"):
		boss.animation_player.play(&"dead")
	else:
		_die()


func _exit_state() -> void:
	boss.animation_player.animation_finished.disconnect(_animation_finished_cb)


func _animation_finished(anim_name: StringName) -> void:
	if anim_name == &"dead":
		_die()


func _die() -> void:
	boss.queue_free()
