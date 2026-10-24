class_name BossFurnaceIdleState
extends BossStateNode


const CHANCE_OF_GOING_TO_SUMMON_SPOT: float = 0.5

@export var idle_duration: float = 2.5

var _elapsed_time: float = 0.0
var obj: EnemyBossFurnace


func _post_setup() -> void:
	obj = boss.object as EnemyBossFurnace


func _enter_state() -> void:
	_elapsed_time = 0.0
	if obj.animation_player.has_animation(&"idle"):
		obj.animation_player.play(&"idle")


func _exit_state() -> void:
	_elapsed_time = 0.0


func _state_process(delta: float) -> void:
	_elapsed_time += delta
	if _elapsed_time >= idle_duration / boss.blackboard.get("phase", 1):
		boss.change_state(_choose_state())


func _choose_state() -> StringName:
	var phase: int = boss.blackboard.get("phase", 1)
	var last_state: StringName = boss.blackboard.get("last_state")
	if phase == 1:
		if last_state == "shooting":
			return &"running"
		else:
			return &"shooting"
	elif phase == 2:
		if last_state == "disabled":
			return &"shooting"
		elif last_state == "shooting":
			return &"shooting_missile"
		elif last_state == "shooting_missile" and randf() < CHANCE_OF_GOING_TO_SUMMON_SPOT:
			return &"going_to_summon_spot"
		else:
			return &"running"
	return &"shooting"
