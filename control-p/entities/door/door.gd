@tool
extends Node3D


const LAYER_WORLD: int = 1 << 0

@export var height: float = 128.0
@export var speed: float = 200.0
@export var key: String = ""
@export var starts_open: bool = false
@export var wait: float = 3.0

var _closed_pos: Vector3
var _open_pos: Vector3
var _is_open: bool = false
var _moving: bool = false


func _ready():
	for child in get_children():
		if child is CollisionShape3D:
			var body := child.get_parent()
			if body is PhysicsBody3D:
				body.collision_layer = LAYER_WORLD
				body.collision_mask = 0
	
	_closed_pos = global_position
	
	var dir := Vector3.UP
	
	_open_pos = _closed_pos + dir * height
	
	if starts_open:
		global_position = _open_pos
		_is_open = true


func use(player: PlayerComponent) -> void:
	if _moving or not _can_open(player):
		return
	
	if _is_open:
		close()
	else:
		open()


func _can_open(player) -> bool:
	if key == "":
		return true
	return player.has_key(key)


func open():
	_move_to(_open_pos)
	_is_open = true
	
	if wait > 0:
		await get_tree().create_timer(wait).timeout
		close()

func close():
	_move_to(_closed_pos)
	_is_open = false

func _move_to(target: Vector3):
	_moving = true
	
	while global_position.distance_to(target) > 1.0:
		var dir = (target - global_position).normalized()
		global_position += dir * speed * get_process_delta_time()
		await get_tree().process_frame
	
	global_position = target
	_moving = false
