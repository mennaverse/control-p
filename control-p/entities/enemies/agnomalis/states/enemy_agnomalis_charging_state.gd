class_name EnemyAgnomalisChargingState
extends EnemyStateNode


@export var time_to_charge: float = 5.0

var _enemy: EnemyAgnomalis
var _elapsed_time: float = 0.0
var _audio: AudioReference


func _post_setup() -> void:
	_audio = AudioReferences.get_audio(
			AudioPath.ENEMY,
			AudioPath.AGNOMALIS,
			AudioPath.CHARGING
	)
	_enemy = state_machine.enemy


func _enter_state() -> void:
	if _enemy.animation_player.has_animation(&"charging"):
		_enemy.animation_player.play(&"charging")
	_enemy.stream = AudioManager.play_audio_3d(_audio, _enemy.global_position)


func _exit_state() -> void:
	_elapsed_time = 0.0


func _state_process(delta: float) -> void:
	_elapsed_time += delta
	if _elapsed_time >= time_to_charge:
		_elapsed_time = 0.0
		state_machine.change_state(&"shooting_charged")
