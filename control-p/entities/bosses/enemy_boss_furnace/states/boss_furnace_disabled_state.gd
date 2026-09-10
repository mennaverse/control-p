class_name BossFurnaceDisabledState
extends BossStateNode


@export var time_to_recover: float = 6.0

var _elapsed_time: float = 0.0
var _changed_phase_cb: Callable


func _enter_state() -> void:
	_elapsed_time = 0.0
	_changed_phase_cb = _on_enemy_changed_phase
	boss.changed_phase.connect(_changed_phase_cb)
	if boss.animation_player.has_animation(&"disabled"):
		boss.animation_player.play(&"disabled")
	boss.set_vulnerable(true)
	boss.set_vulnerability_particles(true)


func _exit_state() -> void:
	boss.changed_phase.disconnect(_changed_phase_cb)
	boss.set_vulnerable(false)
	boss.set_vulnerability_particles(false)


func _state_physics_process(_delta: float) -> void:
	if boss.velocity.length() > 0.0:
		boss.move_and_slide()
	boss.velocity = boss.velocity.move_toward(Vector3.ZERO, 0.4)


func _state_process(delta: float) -> void:
	_elapsed_time += delta
	if boss.health.current_health <= 0:
		boss.change_state(&"dying")
		return
	if _elapsed_time >= time_to_recover / boss.blackboard.get("phase", 1):
		boss.change_state(&"idle")


func _on_enemy_changed_phase(_new_phase: int) -> void:
	boss.change_state(&"idle")
