class_name BossFurnaceAsleepState
extends BossStateNode


func _enter_state() -> void:
	boss.animation_player.animation_finished.connect(_on_animation_finished)
	if boss.animation_player.has_animation(&"disabled"):
		boss.animation_player.play_backwards(&"disabled")
	else:
		boss.change_state(&"idle")


func _exit_state() -> void:
	boss.animation_player.animation_finished.disconnect(_on_animation_finished)


func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"disabled":
		boss.change_state(&"idle")
