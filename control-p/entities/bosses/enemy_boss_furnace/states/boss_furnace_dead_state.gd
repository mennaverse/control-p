class_name BossFurnaceDeadState
extends BossStateNode


func _enter_state() -> void:
	boss.animation_player.animation_finished.connect(_on_animation_finished)
	if boss.animation_player.has_animation(&"dead"):
		boss.animation_player.play(&"dead")
	else:
		_die()


func _exit_state() -> void:
	boss.animation_player.animation_finished.disconnect(_on_animation_finished)


func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"dead":
		_die()


func _die() -> void:
	boss.queue_free()
