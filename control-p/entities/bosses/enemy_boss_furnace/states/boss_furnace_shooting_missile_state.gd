class_name BossFurnaceShootingMissileState
extends BossStateNode


@export var missile_scene: PackedScene
@export var missiles_to_fire: int = 5
@export var fire_rate: float = 0.8

var _elapsed_time: float = 0.0
var _missiles_fired: int = 0
var obj: EnemyBossFurnace


func _post_setup() -> void:
	obj = boss.object as EnemyBossFurnace


func _enter_state() -> void:
	if obj.animation_player.has_animation(&"spinning"):
		obj.animation_player.play(&"spinning")


func _exit_state() -> void:
	_elapsed_time = 0.0
	_missiles_fired = 0


func _state_process(delta: float) -> void:
	_elapsed_time += delta
	if _elapsed_time >= fire_rate:
		_elapsed_time = 0.0
		_spawn_missile()


func _spawn_missile() -> void:
	var missile: Missile = missile_scene.instantiate() as Missile
	missile.position = obj.missile_muzzle.global_position
	missile.parabolic = true
	obj.add_sibling(missile)
	missile.set_target_position(boss.player.global_position)
	_missiles_fired += 1
	if _missiles_fired >= missiles_to_fire:
		boss.change_state(&"idle")
