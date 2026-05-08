class_name BossFurnaceShootingMissileState
extends BossState


@export var missile_scene: PackedScene
@export var missiles_to_fire: int = 5
@export var fire_rate: float = 0.8

var _elapsed_time: float = 0.0
var _missiles_fired: int = 0


func _enter(_enemy: BossBase) -> void:
	if _enemy.animation_player.has_animation(&"spinning"):
		_enemy.animation_player.play(&"spinning")


func _process(_enemy: BossBase, _delta: float) -> void:
	_elapsed_time += _delta
	if _elapsed_time >= fire_rate:
		_elapsed_time = 0.0
		spawn_missile(_enemy as EnemyBossFurnace)


func _exit(_enemy: BossBase) -> void:
	_elapsed_time = 0.0
	_missiles_fired = 0


func spawn_missile(_enemy: EnemyBossFurnace) -> void:
	var missile: Missile = missile_scene.instantiate() as Missile
	missile.position = _enemy.missile_muzzle.global_position
	missile.parabolic = true
	_enemy.get_parent().add_child(missile)
	missile.set_target_position(_enemy.player.global_position)
	_missiles_fired += 1
	if _missiles_fired >= missiles_to_fire:
		_enemy.change_state(&"idle")
