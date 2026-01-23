class_name WanderingState
extends EnemyState


@export var wander_radius: float = 10.0
@export var speed: float = 7.0

var _destination: Vector3 = Vector3.ZERO
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _initial_position: Vector3 = Vector3.ZERO


func _enter(enemy: EnemyBase) -> void:
	enemy.blackboard.set_value(
		Blackboard.NAV_STATUS,
		NavAgentFinishedSensor.NavStatus.RUNNING
	)
	
	if _initial_position == Vector3.ZERO:
		_initial_position = enemy.global_position
	
	_destination = get_wander_point(enemy)
	enemy.nav_agent.target_position = _destination
	print(_destination)


func _physics_process(enemy: EnemyBase, delta: float) -> void:
	var status: NavAgentFinishedSensor.NavStatus = enemy.blackboard.get_value(
		Blackboard.NAV_STATUS,
		NavAgentFinishedSensor.NavStatus.RUNNING
	)
	
	if status != NavAgentFinishedSensor.NavStatus.RUNNING:
		enemy.velocity = Vector3.ZERO
		enemy.nav_agent.target_position = Vector3.ZERO
		enemy.blackboard.set_value(
			Blackboard.NAV_STATUS,
			NavAgentFinishedSensor.NavStatus.RUNNING
		)
		enemy.move_and_slide()
		return
	
	
	if not enemy.nav_agent.is_navigation_finished():
		var next_pos: Vector3 = enemy.nav_agent.get_next_path_position()
		var dir: Vector3 = enemy.global_position.direction_to(next_pos)
		enemy.velocity.x = dir.x * speed
		enemy.velocity.z = dir.z * speed
	else:
		enemy.velocity.x = 0
		enemy.velocity.z = 0
	
	if not enemy.is_on_floor():
		enemy.velocity.y -= _gravity * delta
	
	enemy.move_and_slide()


func get_wander_point(enemy: EnemyBase) -> Vector3:
	var origin: Vector3 = enemy.blackboard.get_value(
		Blackboard.WANDER_ORIGIN,
		enemy.global_transform.origin
	)

	var nav_map: RID = enemy.nav_agent.get_navigation_map()

	const MAX_TRIES: int = 12
	const MAX_SNAP_DIST: float = 1.0

	for i in MAX_TRIES:
		# ângulo aleatório
		var angle := randf() * TAU

		# distribuição uniforme no círculo
		var dist := sqrt(randf()) * wander_radius

		var candidate := origin + Vector3(
			cos(angle) * dist,
			0.0,
			sin(angle) * dist
		)

		var snapped: Vector3 = NavigationServer3D.map_get_closest_point(
			nav_map,
			candidate
		)

		if candidate.distance_to(snapped) > MAX_SNAP_DIST:
			continue

		if origin.distance_to(snapped) > wander_radius:
			continue

		enemy.nav_agent.set_target_position(snapped)
		if not enemy.nav_agent.is_target_reachable():
			continue

		return snapped

	# fallback: fica onde está
	return enemy.global_transform.origin
