class_name BossFurnaceDeadState
extends BossStateNode


var obj: EnemyBossFurnace


func _post_setup() -> void:
	obj = boss.object as EnemyBossFurnace


func _enter_state() -> void:
	obj.animation_player.animation_finished.connect(_on_animation_finished)
	if obj.animation_player.has_animation(&"dead"):
		obj.animation_player.play(&"dead")
	else:
		_die()


func _exit_state() -> void:
	obj.animation_player.animation_finished.disconnect(_on_animation_finished)


func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"dead":
		_die()


func _die() -> void:
	obj.queue_free()
