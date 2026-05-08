class_name BossFurnaceDisabledState
extends BossState


@export var time_to_recover: float = 6.0

var _elapsed_time: float = 0.0


func _enter(_enemy: BossBase) -> void:
	_elapsed_time = 0.0
	_enemy.changed_phase.connect(_on_enemy_changed_phase.bind(_enemy))
	if _enemy.animation_player.has_animation(&"disabled"):
		_enemy.animation_player.play(&"disabled")
	_enemy.set_vulnerable(true)
	_enemy.set_vulnerability_particles(true)


func _exit(_enemy: BossBase) -> void:
	_enemy.changed_phase.disconnect(_on_enemy_changed_phase.bind(_enemy))
	_enemy.set_vulnerable(false)
	_enemy.set_vulnerability_particles(false)


func _physics_process(_enemy: BossBase, _delta: float) -> void:
	_enemy.velocity = _enemy.velocity.move_toward(Vector3.ZERO, 0.4)


func _process(_enemy: BossBase, delta: float) -> void:
	_elapsed_time += delta
	if _enemy.health.current_health <= 0:
		_enemy.change_state(&"dying")
		return

	if _elapsed_time >= time_to_recover / _enemy.blackboard.get("phase", 1):
		_enemy.change_state(&"idle")


func _on_enemy_changed_phase(_new_phase: int, _enemy: BossBase) -> void:
	_enemy.change_state(&"idle")
