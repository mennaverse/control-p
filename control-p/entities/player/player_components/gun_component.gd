class_name GunComponent
extends Node


signal bullet_shot(bullet_type: BulletType, amount: int)
signal bullet_type_upgraded(new_bullet_type: BulletType)
signal bullet_type_changed(new_bullet_type: BulletType)


@export_category("References")
@export var bullet_scene: PackedScene
@export var camera: Camera3D
@export var muzzle: Marker3D
@export var bullets_node: Node3D
@export var sub_viewport_camera: Camera3D
@export var shooting_arm: ShootingArm

@export_category("Settings")
@export var shoot_frequency: float = 0.2

var current_bullet_type: BulletType
var current_bullet_type_index: int = 0
var is_shooting: bool = false
var shoot_timer: float = 0.0
var bullet_type_input_map: Dictionary[StringName, BulletType] = {}
var bullet_types: Array[BulletType] = []


func _ready() -> void:
	bullet_types = BulletManager.types
	
	for bt in bullet_types:
		bullet_type_input_map.set("ammo_%s" % bt.type, bt)
		bt.remaining_ammo = bt.default_ammo_amount
	
	bullet_type_changed.connect(shooting_arm.change_arm_from_changed)


func _input(event: InputEvent) -> void:
	_handle_bullet_type_input(event)
	
	if event.is_action_pressed("shoot") and PlayerManager.can_move:
		_start_shooting()
	
	if not PlayerManager.can_move:
		is_shooting = false
	
	if event.is_action_released("shoot"):
		if not Input.is_action_pressed("shoot"):
			is_shooting = false


func _process(delta: float) -> void:
	if not is_shooting:
		# TODO: play no ammo sound
		return
	
	shoot_timer += delta
	if shoot_timer >= shoot_frequency:
		shoot()
		shoot_timer = 0.0


func _start_shooting() -> void:
	if not _has_ammo():
		# TODO: play sound of no have that ammo type
		return
	
	is_shooting = true
	shoot_timer = 0.0
	shoot()


func _has_ammo() -> bool:
	return current_bullet_type != null and current_bullet_type.remaining_ammo > 0


func shoot() -> void:
	if shooting_arm.arm_hidden:
		return
	
	if not _has_ammo():
		# TODO: play sound no ammo for this type
		return
	
	var audio: AudioReference = AudioReferences.get_audio(
		AudioPath.PLAYER,
		AudioPath.SHOOT,
	)
	AudioManager.play_audio(audio)
	
	if not BulletManager.infinite_ammo_general and not current_bullet_type.infinite_ammo:
		current_bullet_type.remaining_ammo = maxi(current_bullet_type.remaining_ammo - 1, 0)
	
	var muzzle_pos: Vector3 = muzzle.global_position
	var target: Vector3 = get_aim_direction()
	
	var bullet: Node3D = BulletManager.get_bullet()
	
	bullet.global_position = muzzle_pos
	bullet.global_transform.basis = Basis.looking_at(target)
	
	shooting_arm.shoot()
	bullet_shot.emit(current_bullet_type, current_bullet_type.remaining_ammo)
	bullet.fire(target, current_bullet_type)


func set_bullet_type(type: BulletType, from_upgrade: bool = false) -> void:
	current_bullet_type = type
	current_bullet_type_index = bullet_types.find(type)
	if from_upgrade:
		bullet_type_upgraded.emit(type)
	else:
		bullet_type_changed.emit(type)


func get_aim_direction() -> Vector3:
	var viewport: Viewport = get_viewport()
	var center: Vector2 = viewport.get_visible_rect().size * 0.5
	
	var dir: Vector3 = camera.project_ray_normal(center)
	
	return dir.normalized()


func _handle_bullet_type_input(event: InputEvent) -> void:
	var changed: bool = false
	var last_bullet_type: BulletType = current_bullet_type
	
	if event.is_action_pressed("ammo_previous"):
		_bullet_type_previous()
	elif event.is_action_pressed("ammo_next"):
		_bullet_type_next()
	
	for action: StringName in bullet_type_input_map.keys():
		var bt: BulletType = bullet_type_input_map[action]
		
		if event.is_action_pressed(action) and PlayerManager.has_bullet_upgrade(bt):
			current_bullet_type = bt
			current_bullet_type_index = bullet_types.find(bt)
			break
	
	changed = last_bullet_type != current_bullet_type
	
	if not changed:
		return
	
	bullet_type_changed.emit(current_bullet_type)


func _bullet_type_previous() -> void:
	var start_index: int = current_bullet_type_index
	
	while true:
		current_bullet_type_index -= 1
		if current_bullet_type_index < 0:
			current_bullet_type_index = bullet_types.size() - 1
		
		var prev_type: BulletType = bullet_types[current_bullet_type_index]
		
		if PlayerManager.has_bullet_upgrade(prev_type):
			set_bullet_type(prev_type)
			return
		
		if current_bullet_type_index == start_index:
			return


func _bullet_type_next() -> void:
	var start_index: int = current_bullet_type_index
	
	while true:
		current_bullet_type_index = (current_bullet_type_index + 1) % bullet_types.size()
		var next_type: BulletType = bullet_types[current_bullet_type_index]
		
		if PlayerManager.has_bullet_upgrade(next_type):
			set_bullet_type(next_type)
			return
		
		if current_bullet_type_index == start_index:
			return
