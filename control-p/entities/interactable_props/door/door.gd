@tool
extends StaticBody3D


@export var can_open: bool = true
@export var interactable: bool = true
@export var height: float = 10.0
@export var speed: float = 10.0
@export var key: String = ""
@export var starts_open: bool = false
@export var wait: float = 3.0
@export var push_player: bool = true
@export var angle_to_push_player: float = 0.0
@export var keep_open: bool = false
@export var target_name: String = ""
@export var activatable: bool = false

var area: Area3D
var _closed_pos: Vector3
var _open_pos: Vector3
var _is_open: bool = false
var _moving: bool = false
var _overlapping_players: Array[PhysicsBody3D] = []


func _func_godot_apply_properties(entity_properties: Dictionary) -> void:
	angle_to_push_player = entity_properties.get("angles", Vector3()).y


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	if activatable:
		add_to_group("activatables")
	
	var col: CollisionShape3D = CollisionShape3D.new()
	for child in get_children():
		if child is CollisionShape3D:
			col.shape = child.shape.duplicate()
		if child is MeshInstance3D:
			child.ignore_occlusion_culling = true
	
	area = Area3D.new()
	area.body_entered.connect(_area_on_body_entered)
	area.body_exited.connect(_area_on_body_exited)
	add_child(area)
	area.add_child(col)
	
	_closed_pos = global_position
	
	var dir: Vector3 = Vector3.UP
	
	_open_pos = _closed_pos + dir * height
	
	if starts_open or _was_triggered():
		global_position = _open_pos
		_is_open = true


func _was_triggered() -> bool:
	if not activatable or target_name.is_empty():
		return false

	return PlayerManager.triggered_events.has(target_name)


func _process(delta: float) -> void:
	if _overlapping_players.is_empty():
		return
	
	for player in _overlapping_players:
		_push_player_out(player, delta)


func use(player: Player) -> void:
	if _moving:
		return
	
	if not _can_open(player):
		# TODO: Give visual feedback "cannot open this door yet"
		return
	
	_activate()


func _activate(_activator: Activator = null) -> void:
	if _is_open:
		close()
	else:
		open()


func _can_open(player: Player) -> bool:
	if key.is_empty():
		return true
	return player.has_key(key)


func open() -> void:
	_move_to(_open_pos)
	_is_open = true
	
	if wait > 0 and not keep_open:
		var tween: Tween = create_tween()
		tween.tween_callback(close).set_delay(wait)


func close() -> void:
	_move_to(_closed_pos)
	_is_open = false


func _move_to(target: Vector3) -> void:
	_moving = true
	
	var distance: float = global_position.distance_to(target)
	var duration: float = distance / speed
	
	var tween: Tween = create_tween()
	tween.tween_property(self, "global_position", target, duration)
	await tween.finished
	
	_moving = false


func _get_push_direction(player: Node3D) -> Vector3:
	var door_forward: Vector3 = -transform.basis.z \
		.rotated(Vector3.UP, deg_to_rad(angle_to_push_player)) \
		.normalized()
	var to_player: Vector3 = (player.global_position - global_position).normalized()
	
	if door_forward.dot(to_player) >= 0:
		return door_forward
	
	return -door_forward


func _push_player_out(player: CharacterBody3D, delta: float) -> void:
	var dir: Vector3 = _get_push_direction(player)
	var push_speed: float = speed * 1.0
	
	player.global_position += dir * push_speed * delta


func _is_player_still_inside(player: CharacterBody3D) -> bool:
	if not area.overlaps_body(player):
		_overlapping_players.erase(player)
		return false
	
	return true


func _area_on_body_entered(body: PhysicsBody3D) -> void:
	if body.is_in_group("player"):
		_overlapping_players.append(body)


func _area_on_body_exited(body: PhysicsBody3D) -> void:
	if body.is_in_group("player"):
		_overlapping_players.erase(body)
