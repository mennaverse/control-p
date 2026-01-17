class_name GunComponent
extends Node


signal bullet_type_changed(new_bullet_type: GameEnums.BulletTypes)


const GUN_CULL_LAYER: int = 1 >> 20
const AMMO_INPUT_MAP: Dictionary[String, GameEnums.BulletTypes] = {
	"ammo_normal": GameEnums.BulletTypes.NORMAL,
	"ammo_flame": GameEnums.BulletTypes.FLAME,
	"ammo_dense": GameEnums.BulletTypes.DENSE,
	"ammo_electric": GameEnums.BulletTypes.ELECTRIC,
}


@export_category("References")
@export var bullet_scene: PackedScene
@export var camera: Camera3D
@export var muzzle: Marker3D
@export var player_node: Player
@export var player: PlayerComponent
@export var bullets_node: Node3D
@export var sub_viewport_camera: Camera3D
@export var shooting_arm: ShootingArm

@export_category("Settings")
@export var infinite_ammo_any: bool = false
@export var shoot_frequency: float = 0.2
@export var infinite_ammo_type: Dictionary[GameEnums.BulletTypes, bool] = {
	GameEnums.BulletTypes.NORMAL: false,
	GameEnums.BulletTypes.FLAME: false,
	GameEnums.BulletTypes.DENSE: false,
	GameEnums.BulletTypes.ELECTRIC: false,
}
@export var has_ammo_type: Dictionary[GameEnums.BulletTypes, bool] = {
	GameEnums.BulletTypes.NORMAL: true,
	GameEnums.BulletTypes.FLAME: false,
	GameEnums.BulletTypes.DENSE: false,
	GameEnums.BulletTypes.ELECTRIC: false,
}
@export var default_amount_ammo: Dictionary[GameEnums.BulletTypes, int] = {
	GameEnums.BulletTypes.NORMAL: 50,
	GameEnums.BulletTypes.FLAME: 25,
	GameEnums.BulletTypes.DENSE: 25,
	GameEnums.BulletTypes.ELECTRIC: 25,
}
@export var max_amount_ammo: Dictionary[GameEnums.BulletTypes, int] = {
	GameEnums.BulletTypes.NORMAL: 75,
	GameEnums.BulletTypes.FLAME: 25,
	GameEnums.BulletTypes.DENSE: 25,
	GameEnums.BulletTypes.ELECTRIC: 25,
}

var current_ammo: GameEnums.BulletTypes = GameEnums.BulletTypes.NORMAL
var current_ammo_index: int = 0
var is_shooting: bool = false
var shoot_timer: float = 0.0

@onready var bullet_pool: BulletPool = BulletPool.new(50, bullets_node, bullet_scene)
@onready var remaining_amount_ammo: Dictionary[GameEnums.BulletTypes, int] = default_amount_ammo
@onready var bullet_types: Array = GameEnums.BulletTypes.values()


func _ready() -> void:
	bullet_type_changed.connect(shooting_arm.change_arm)


func _input(event: InputEvent) -> void:
	_handle_ammo_input(event)
	
	if event.is_action_pressed("shoot"):
		_start_shooting()
	
	if event.is_action_released("shoot"):
		if not Input.is_action_pressed("shoot"):
			is_shooting = false


func _process(delta: float) -> void:
	sub_viewport_camera.global_transform = player_node.global_transform
	
	if not is_shooting:
		# TODO: play no ammo sound
		return
	
	shoot_timer += delta
	if shoot_timer > shoot_frequency:
		shoot()
		shoot_timer = 0.0


func _start_shooting() -> void:
	if not has_ammo_type[current_ammo]:
		# TODO: play sound of no have that ammo type
		return
	
	is_shooting = true
	await get_tree().process_frame
	
	shoot()
	
	shoot_timer = 0.0


func shoot() -> void:
	if shooting_arm.arm_hidden:
		return
	
	if remaining_amount_ammo[current_ammo] <= 0:
		# TODO: play sound no ammo for this type
		return
	
	var audio: AudioReference = AudioReferences.get_audio(
		AudioReference.PLAYER,
		AudioReference.SHOOT,
	)
	AudioManager.play_audio(audio)
	
	if not infinite_ammo_any and not infinite_ammo_type[current_ammo]:
		remaining_amount_ammo[current_ammo] = maxi(remaining_amount_ammo[current_ammo] - 1, 0)
	
	var muzzle_pos: Vector3 = muzzle.global_position
	var target: Vector3 = get_aim_direction()
	
	var bullet: Bullet = bullet_pool.get_bullet()
	
	bullet.global_position = muzzle_pos
	bullet.global_transform.basis = Basis.looking_at(target)
	
	shooting_arm.shoot()
	bullet.fire(target, current_ammo)


func set_ammo(type: GameEnums.BulletTypes) -> void:
	current_ammo = type
	current_ammo_index = bullet_types.find(type)
	bullet_type_changed.emit(current_ammo)


func get_aim_direction() -> Vector3:
	var viewport: Viewport = get_viewport()
	var center: Vector2 = viewport.get_visible_rect().size * 0.5
	
	var dir: Vector3 = camera.project_ray_normal(center)
	
	return dir.normalized()


func _handle_ammo_input(event: InputEvent) -> void:
	var changed: bool = false
	var last_bullet_type: GameEnums.BulletTypes = current_ammo
	var last_bullet_type_index: int = current_ammo_index
	
	if event.is_action_pressed("ammo_previous"):
		_ammo_previous()
	elif event.is_action_pressed("ammo_next"):
		_ammo_next()
	
	for action: String in AMMO_INPUT_MAP.keys():
		if event.is_action_pressed(action):
			current_ammo = AMMO_INPUT_MAP[action]
			current_ammo_index = bullet_types.find(current_ammo)
			break
	
	changed = (
		last_bullet_type != current_ammo
		and last_bullet_type_index != current_ammo_index
	)
	
	if not changed:
		return
	
	if not has_ammo_type[current_ammo]:
		current_ammo = last_bullet_type
		current_ammo_index = last_bullet_type_index
	else:
		bullet_type_changed.emit(current_ammo)


func _ammo_previous() -> void:
	var start_index: int = current_ammo_index

	while true:
		current_ammo_index -= 1
		if current_ammo_index < 0:
			current_ammo_index = bullet_types.size() - 1
		
		var prev_type: GameEnums.BulletTypes = \
			bullet_types[current_ammo_index] as GameEnums.BulletTypes
		
		if has_ammo_type.get(prev_type, false):
			set_ammo(prev_type)
			return
		
		if current_ammo_index == start_index:
			return


func _ammo_next() -> void:
	var start_index: int = current_ammo_index
	
	while true:
		current_ammo_index = (current_ammo_index + 1) % GameEnums.BulletTypes.size()
		var next_type: GameEnums.BulletTypes = \
			bullet_types[current_ammo_index] as GameEnums.BulletTypes
		
		if has_ammo_type.get(next_type, false):
			set_ammo(next_type)
			return
		
		if current_ammo_index == start_index:
			return


class BulletPool extends RefCounted:
	var parent: Node
	var bullet_scene: PackedScene
	var bullets: Array[Bullet] = []
	
	func _init(_default_bullet_instances: int, _parent: Node, _bullet_scene: PackedScene) -> void:
		parent = _parent
		bullet_scene = _bullet_scene
		for _i in _default_bullet_instances:
			_instantiate_bullet()
	
	func get_bullet() -> Bullet:
		var remaining_bullets: Array[Bullet] = bullets.filter(
			func(b: Bullet) -> bool: return not b.visible
		)
		
		var bullet: Bullet
		if remaining_bullets.is_empty():
			bullet = _instantiate_bullet()
		else:
			bullet = remaining_bullets[0]
		
		return bullet
	
	func _instantiate_bullet() -> Bullet:
		var bullet: Bullet = bullet_scene.instantiate()
		parent.add_child.call_deferred(bullet)
		bullets.append(bullet)
		return bullet
