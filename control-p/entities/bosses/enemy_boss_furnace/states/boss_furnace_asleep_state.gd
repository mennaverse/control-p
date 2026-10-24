class_name BossFurnaceAsleepState
extends BossStateNode


var turn_on_audio: AudioReference
var obj: EnemyBossFurnace


func _post_setup() -> void:
	obj = boss.object as EnemyBossFurnace
	turn_on_audio = AudioReferences.get_audio(
		AudioPath.BOSS,
		AudioPath.FURNACE,
		AudioPath.TURN_ON
	)


func _enter_state() -> void:
	obj.animation_player.animation_finished.connect(_on_animation_finished)
	if obj.animation_player.has_animation(&"disabled"):
		obj.animation_player.play_backwards(&"disabled")
		AudioManager.play_audio_3d(turn_on_audio, obj.global_position)
	else:
		_on_animation_finished(&"disabled")


func _exit_state() -> void:
	obj.animation_player.animation_finished.disconnect(_on_animation_finished)


func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"disabled":
		boss.change_state(&"idle")
