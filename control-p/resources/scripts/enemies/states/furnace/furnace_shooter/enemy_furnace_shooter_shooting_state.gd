class_name EnemyFurnaceShooterShootingState
extends EnemyState


func _enter(_enemy: EnemyBase) -> void:
	if _enemy.animation_player.has_animation(&"shooting"):
		_enemy.animation_player.animation_finished.connect(_on_shooting_animation_finished.bind(_enemy))
		_enemy.animation_player.play(&"shooting")


func _exit(_enemy: EnemyBase) -> void:
	_enemy._shoot_fire_timer = 0.0
	if _enemy.animation_player.has_animation(&"shooting"):
		_enemy.animation_player.animation_finished.disconnect(_on_shooting_animation_finished.bind(_enemy))


func _on_shooting_animation_finished(anim_name: StringName, _enemy: EnemyBase) -> void:
	if anim_name == &"shooting":
		_enemy.change_state(&"jumping")
