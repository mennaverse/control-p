@tool
extends StaticBody3D


const OPEN_STATE_KEY: String = "open"

@export var mesh_instance: MeshInstance3D
@export var activatable: bool = false
@export var height_offset: float = 10.0
@export var speed: float = 10.0
@export var starts_open: bool = false
@export var wait: float = 3.0
@export var push_player: bool = true
@export var angle_to_push_player: float = 0.0
@export var one_shot: bool = false
@export var receivers: String = ""
@export var receivers_array: Array[String] = []
@export var required_activation_count: int = 0
@export var show_cannot_use: bool = false

var area: Area3D
var _closed_pos: Vector3
var _open_pos: Vector3
var _is_open: bool = false
var _moving: bool = false
var _overlapping_players: Array[PhysicsBody3D] = []
var _was_activated: bool = false
var _activated_by: Array[Activator] = []
var _sliding_audio: AudioReference


func _func_godot_apply_properties(properties: Dictionary) -> void:
	angle_to_push_player = properties.get("angles", Vector3()).y

	receivers = properties.get("receivers", "")
	receivers_array = []
	receivers_array.append_array(receivers.split(" ", false))
	required_activation_count = receivers_array.size()

	activatable = properties.get("activatable", false)
	if activatable:
		add_to_group("activatables", true)

	show_cannot_use = properties.get("show_cannot_use", false)

	height_offset = properties.get("height_offset", -1.0)
	speed = properties.get("speed", 10.0)
	starts_open = properties.get("starts_open", false)
	wait = properties.get("wait", 3.0)
	push_player = properties.get("push_player", true)
	one_shot = properties.get("one_shot", false)

	collision_layer = 1 << 3
	for child in get_children():
		if child is MeshInstance3D:
			mesh_instance = child
			break


func _ready() -> void:
	if Engine.is_editor_hint():
		return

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

	_sliding_audio = AudioReferences.get_audio(
		AudioPath.ENVIRONMENT,
		AudioPath.DOOR,
		AudioPath.SLIDING
	)
	
	_closed_pos = global_position
	
	var dir: Vector3 = Vector3.UP
	_open_pos = (
			_closed_pos
			+ mesh_instance.get_aabb().size.y
			* dir
			+ (Vector3.UP * height_offset)
	)

	var entity_name: String = name
	if PlayerManager.has_entity_state(entity_name):
		var state_dict: Dictionary = PlayerManager.get_entity_state(entity_name)
		if state_dict.get(OPEN_STATE_KEY, false):
			global_position = _open_pos
			_is_open = true
		else:
			global_position = _closed_pos
			_is_open = false
		return

	if starts_open or _was_triggered():
		global_position = _open_pos
		_is_open = true


func _was_triggered() -> bool:
	if not activatable or receivers_array.is_empty():
		return false

	var has_all_targets: bool = true
	for target_name in receivers_array:
		if not PlayerManager.triggered_events.has(target_name):
			has_all_targets = false
			break

	return has_all_targets


func _process(delta: float) -> void:
	if _overlapping_players.is_empty():
		return
	
	for player in _overlapping_players:
		_push_player_out(player, delta)


func _on_activator_restored(activator: Activator) -> void:
	if _was_triggered():
		return

	_activate(activator)


func use(player: Player) -> void:
	if not _can_open(player):
		# TODO: Give visual feedback "cannot open this door yet"
		return
	
	_activate()


func can_use(player: Player) -> bool:
	if activatable:
		return false

	return _can_open(player)


func why_cannot_use(_player: Player) -> String:
	if not show_cannot_use:
		return ""

	var missing_activators: Array[String] = []
	for receiver in receivers_array:
		if not PlayerManager.triggered_events.has(receiver):
			missing_activators.append(tr(receiver)) 

	if not missing_activators.is_empty():
		return tr("Missing Activators Colon") + " " + ", ".join(missing_activators) + "."

	return ""


func _activate(_activator: Activator = null) -> void:
	if not activatable:
		toggle()
		return

	if not _activator or not _activator.targets.has(self):
		return

	if _activated_by.has(_activator):
		return

	_activated_by.append(_activator)
	required_activation_count -= 1

	if _can_open(null):
		toggle()


func toggle() -> void:
	if one_shot and _was_activated:
		return

	if _is_open:
		close()
	else:
		open()

	_was_activated = true


func _can_open(_player: Player) -> bool:
	if _moving:
		return false

	if one_shot and _was_activated:
		return false

	return required_activation_count <= 0



func open() -> void:
	_move_to(_open_pos)
	_is_open = true
	PlayerManager.set_entity_state(name, {
		OPEN_STATE_KEY: true
	})
	
	if wait > 0 and not one_shot:
		var tween: Tween = create_tween()
		tween.tween_callback(close).set_delay(wait)


func close() -> void:
	_move_to(_closed_pos)
	_is_open = false
	PlayerManager.set_entity_state(name, {
		OPEN_STATE_KEY: false
	})


func _move_to(target: Vector3) -> void:
	_moving = true
	
	var distance: float = global_position.distance_to(target)
	var duration: float = distance / speed

	var stream: AudioStreamPlayer3D = AudioManager.play_audio_3d(
			_sliding_audio,
			global_position,
	)
	
	var tween: Tween = create_tween()
	tween.tween_property(self, "global_position", target, duration)
	await tween.finished
	
	if stream:
		AudioManager.stop_audio_3d(stream)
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
