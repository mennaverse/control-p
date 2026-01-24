class_name PlayerInViewSensor
extends EnemySensor


var _player: Player


func _ready() -> void:
	await enemy.get_tree().process_frame
	_player = enemy.get_tree().get_first_node_in_group("player")


func _physics_process(_delta: float) -> void:
	if not _player:
		enemy.blackboard.set_value(Blackboard.PLAYER_IN_VIEW, false)
		return
	
	enemy.blackboard.set_value(Blackboard.PLAYER_IN_CAMERA, is_on_screen(enemy.global_position))
	enemy.blackboard.set_value(Blackboard.PLAYER_IN_VIEW, is_visible())
	enemy.blackboard.set_value(Blackboard.PLAYER_REACHABLE, is_nav_reachable(_player.global_position))
	enemy.blackboard.set_value(
		Blackboard.PLAYER_DISTANCE,
		enemy.global_position.distance_to(_player.global_position)
	)


func is_on_screen(world_pos: Vector3) -> bool:
	var camera: Camera3D = _player.gun.camera
	var screen_pos: Vector2 = camera.unproject_position(world_pos)
	
	var viewport_size: Vector2 = camera.get_viewport().get_visible_rect().size
	
	return (
		screen_pos.x >= 0
		and screen_pos.x <= viewport_size.x
		and screen_pos.y >= 0
		and screen_pos.y <= viewport_size.y
	)


func is_visible() -> bool:
	var space: PhysicsDirectSpaceState3D = _player.gun.camera.get_world_3d().direct_space_state
	
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		_player.global_position,
		enemy.global_position + Vector3(0, 1, 0)
	)
	query.exclude = [_player]
	
	var result: Dictionary = space.intersect_ray(query)
	
	return result.is_empty() or result.collider == self


func is_nav_reachable(to: Vector3) -> bool:
	var path: PackedVector3Array = NavigationServer3D.map_get_path(
		enemy.nav_agent.get_navigation_map(),
		enemy.global_position,
		to,
		false
	)
	
	return path.size() > 1
