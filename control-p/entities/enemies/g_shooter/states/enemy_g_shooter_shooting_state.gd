class_name EnemyGShooterShootingState
extends EnemyStateNode


@export var enemy_bullet_type: EnemyBulletType
@export var shoot_interval: float = 1.0

var _shoot_timer: float = 0.0
var _enemy: EnemyGShooter


func _post_setup() -> void:
	_enemy = state_machine.enemy


func _enter_state() -> void:
	if _enemy.animation_player.has_animation(&"shooting"):
		_enemy.animation_player.play(&"shooting")


func _exit_state() -> void:
	_shoot_timer = 0.0


func _state_process(delta: float) -> void:
	_shoot_timer += delta
	if _shoot_timer >= shoot_interval:
		_enemy.shoot(enemy_bullet_type)
		state_machine.change_state(&"jumping")


func _state_physics_process(_delta: float) -> void:
	if _enemy:
		_enemy.update_fall()
		_enemy.move_and_slide()
