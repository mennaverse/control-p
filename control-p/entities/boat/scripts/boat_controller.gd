@tool
class_name BoatController
extends StaticBody3D

@export var receivers: String = "boat_01"
@export var receivers_array: Array[String] = ["boat_01"]
@export var path_id: String = "boat_01"
@export var can_rotate: bool = true
@export var rotate_speed: float = 5.0
@export var one_shot: bool = true
@export var grouped: bool = false
@export var old_parent: Node
@export var nav_region: NavigationRegion3D

var carry_area: BoatCarryArea
var current_point_index: int = 0
var current_speed: float = 5.0
var path_points: Array[BoatPath] = []
var is_moving: bool = false
var reverse: bool = false
var last_position: Vector3
var platform_delta: Vector3


func _func_godot_apply_properties(properties: Dictionary) -> void:
	add_to_group(&"activatables", true)

	receivers = properties.get("receivers", "")
	receivers_array = []
	receivers_array.append_array(receivers.split(" ", false))

	collision_layer = Consts.NAVIGATION_IGNORE_LAYER
	collision_mask = Consts.NAVIGATION_IGNORE_LAYER

	old_parent = get_parent()
	nav_region = NavigationRegion3D.new()
	nav_region.name = name + "_NavigationRegion3D"
	old_parent.add_child(nav_region)
	reparent(nav_region)
	nav_region.owner = owner
	nav_region.navigation_mesh = NavigationMesh.new()
	nav_region.navigation_mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nav_region.navigation_mesh.set_collision_mask_value(Consts.NAVIGATION_IGNORE_LAYER, true)
	nav_region.navigation_mesh.agent_radius = 0.2
	nav_region.navigation_mesh.agent_max_climb = 0.6
	nav_region.navigation_mesh.agent_max_slope = 46.0
	nav_region.bake_navigation_mesh()

	grouped = properties.get("grouped", false)


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	last_position = global_position
	
	for child in get_tree().get_nodes_in_group(&"boat_path_nodes"):
		if child is BoatPathNode:
			if child.path_id == path_id:
				var boat_path: BoatPath = BoatPath.new(
						child.global_position,
						child.order,
						child.speed
				)
				path_points.append(boat_path)
	
	path_points.sort_custom(
		func(a: BoatPath, b: BoatPath) -> bool:
			return a.order < b.order
	)

	reparent.call_deferred(old_parent)
	nav_region.reparent.call_deferred(self)

	if grouped:
		for child in old_parent.get_children():
			if not (child is BoatController or child is NavigationRegion3D):
				child.reparent.call_deferred(self)


func _physics_process(delta: float) -> void:
	var prev_pos: Vector3 = global_position

	if one_shot and not is_moving:
		return
	
	_move_platform(delta)
	
	platform_delta = global_position - prev_pos
	
	if carry_area:
		carry_area.move_bodies(platform_delta)


func _move_platform(delta: float) -> void:
	if not is_moving or path_points.is_empty():
		return
	
	var target: BoatPath = path_points[current_point_index]
	var dir: Vector3 = target.position - global_position
	
	if dir.length() < 0.2:
		if reverse:
			current_point_index -= 1
		else:
			current_point_index += 1
		
		_check_index_is_limit()
		current_speed = path_points[current_point_index].speed
		return
	
	global_position += dir.normalized() * current_speed * delta
	
	if can_rotate:
		var target_rot: Transform3D = global_transform.looking_at(global_position + dir)
		global_transform.basis = global_transform.basis.slerp(
			target_rot.basis,
			delta * rotate_speed
		)

		# nav_region.global_rotation = global_rotation

	# nav_region.global_position = global_position



func _activate(activator: Activator) -> void:
	_start_from_activator(activator)


func _on_activator_restored(activator: Activator) -> void:
	_start_from_activator(activator)


func _start_from_activator(activator: Activator) -> void:
	if activator.parsed_params.is_empty():
		start()
		return

	start(bool(int(activator.parsed_params[0])))


func start(_reverse: bool = false) -> void:
	if path_points.is_empty():
		return
	
	current_point_index = path_points.size() - 1 if _reverse else 0
	is_moving = true
	reverse = _reverse


func _check_index_is_limit() -> void:
	if current_point_index < 0:
		current_point_index = maxi(current_point_index, 0)
		reverse = false
		if one_shot:
			is_moving = false
			global_position = path_points[current_point_index].position
	if current_point_index > path_points.size() - 1:
		current_point_index = path_points.size() - 1
		reverse = true
		if one_shot:
			is_moving = false
			global_position = path_points[current_point_index].position


class BoatPath:
	var position: Vector3 = Vector3.ZERO
	var order: int = 0
	var speed: float = 5.0
	
	func _init(_position: Vector3, _order: int, _speed: float = 5.0) -> void:
		position = _position
		order = _order
		speed = _speed
