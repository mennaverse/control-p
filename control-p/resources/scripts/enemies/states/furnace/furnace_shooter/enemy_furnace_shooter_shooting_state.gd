class_name EnemyFurnaceShooterShootingState
extends EnemyState


@export var enemy_bullet_type: EnemyBulletType
@export var shoot_interval: float = 1.0

var _shoot_timer: float = 0.0


func _enter(_enemy: EnemyBase) -> void:
	if _enemy.animation_player.has_animation(&"shooting"):
		_enemy.animation_player.play(&"shooting")


func _process(_enemy: EnemyBase, _delta: float) -> void:
	_shoot_timer += _delta
	if _shoot_timer >= shoot_interval:
		var enemy: EnemyFurnaceShooter = _enemy as EnemyFurnaceShooter
		enemy.shoot(enemy_bullet_type)
		enemy.change_state(&"jumping")


func _exit(_enemy: EnemyBase) -> void:
	_shoot_timer = 0.0
