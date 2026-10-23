class_name BossFurnaceAsleepState
extends BossStateNode


var turn_on_audio: AudioReference


func _post_setup() -> void:
	turn_on_audio = AudioReferences.get_audio(
		AudioPath.BOSS,
		AudioPath.FURNACE,
		AudioPath.TURN_ON
	)


func _enter_state() -> void:
	boss.animation_player.animation_finished.connect(_on_animation_finished)
	if boss.animation_player.has_animation(&"disabled"):
		boss.animation_player.play_backwards(&"disabled")
		AudioManager.play_audio(turn_on_audio)
	else:
		_on_animation_finished(&"disabled")


func _exit_state() -> void:
	boss.animation_player.animation_finished.disconnect(_on_animation_finished)


func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"disabled":
		boss.change_state(&"idle")
