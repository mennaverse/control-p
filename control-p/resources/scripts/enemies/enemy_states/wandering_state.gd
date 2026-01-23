class_name WanderingState
extends EnemyState


@export var wander_radius: float = 10.0
@export var speed: float = 10.0

var _destination: Vector3 = Vector3.ZERO


func _enter(enemy: EnemyBase) -> void:
	_destination = get_random_nav_point(enemy)


func _physics_process(enemy: EnemyBase, _delta: float) -> void:
	if enemy.blackboard.get_value(Blackboard.NAV_AGENT_FINISHED, false):
		enemy.velocity = Vector3.ZERO
		return
	
	var next_pos: Vector3 = enemy.nav_agent.get_next_path_position()
	var dir: Vector3 = (next_pos - enemy.global_position).normalized()
	
	enemy.velocity = dir * speed
	enemy.move_and_slide()


func get_random_nav_point(enemy: EnemyBase) -> Vector3:
	var nav_map: RID = enemy.nav_agent.get_navigation_map()
	var origin: Vector3 = enemy.blackboard.get_value(
		Blackboard.INITIAL_POSITION,
		enemy.global_position
	)
	
	for i in 10:
		var angle: float = randf() * TAU
		var dist: float = randf() * wander_radius
		var candidate: Vector3 = origin + Vector3(
			cos(angle) * dist,
			0.0,
			sin(angle) * dist
		)
		
		var closest := NavigationServer3D.map_get_closest_point(nav_map, candidate)
		
		if origin.distance_to(closest) <= wander_radius:
			return closest
	
	return origin
