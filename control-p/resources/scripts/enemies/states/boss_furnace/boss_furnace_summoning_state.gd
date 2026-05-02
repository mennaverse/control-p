class_name BossFurnaceSummoningState
extends EnemyState


func _enter(_enemy: EnemyBase) -> void:
	if _enemy.animation_player.has_animation(&"summoning"):
		_enemy.animation_player.animation_finished.connect(_on_animation_finished.bind(_enemy))
		_enemy.animation_player.play(&"summoning")
		_summon()


func _exit(_enemy: EnemyBase) -> void:
	_enemy.animation_player.animation_finished.disconnect(_on_animation_finished.bind(_enemy))


func _summon() -> void:
	print("Summoning minions...")


func _on_animation_finished(anim_name: String, _enemy: EnemyBase) -> void:
	if anim_name == "summoning":
		_enemy.change_state(&"idle")
		return

	_enemy.change_state(&"disabled")
