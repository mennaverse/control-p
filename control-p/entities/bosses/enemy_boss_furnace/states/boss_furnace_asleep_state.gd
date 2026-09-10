class_name BossFurnaceAsleepState
extends BossStateNode


var _animation_finished_cb: Callable


func _enter_state() -> void:
	_animation_finished_cb = _animation_finished
	boss.animation_player.animation_finished.connect(_animation_finished_cb)
	if boss.animation_player.has_animation(&"disabled"):
		boss.animation_player.play_backwards(&"disabled")
	else:
		boss.change_state(&"idle")


func _exit_state() -> void:
	boss.animation_player.animation_finished.disconnect(_animation_finished_cb)


func _animation_finished(anim_name: StringName) -> void:
	if anim_name == &"disabled":
		boss.change_state(&"idle")
