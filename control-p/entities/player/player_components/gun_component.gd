class_name GunComponent
extends Node


signal bullet_shot(bullet_type: BulletType, amount: int)
signal bullet_type_upgraded(new_bullet_type: BulletType)
signal bullet_type_changed(new_bullet_type: BulletType)


@export_category("References")
@export var player: Player
@export var bullet_scene: PackedScene
@export var camera: Camera3D
@export var muzzle: Marker3D
@export var bullets_node: Node3D
@export var sub_viewport_camera: Camera3D
@export var shooting_arm: ShootingArm

@export_category("Settings")
@export var shoot_frequency: float = 0.2
@export var max_aim_distance: float = 1000.0

var is_shooting: bool = false
var shoot_timer: float = 0.0
var bullet_type_input_map: Dictionary[StringName, BulletType] = {}
var shoot_audio: AudioReference


func _ready() -> void:
	bullet_type_changed.connect(shooting_arm.change_arm_from_changed)
	PlayerManager.upgraded.connect(_on_player_upgraded)
	recalculate_bullet_types.call_deferred()
	shoot_audio = AudioReferences.get_audio(
		AudioPath.PLAYER,
		AudioPath.SHOOT,
	)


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
	return PlayerManager.current_bullet_type and PlayerManager.current_bullet_type.remaining_ammo > 0


func recalculate_bullet_types() -> void:
	bullet_type_input_map.clear()
	for bt: BulletType in PlayerManager.get_bullet_types():
		bullet_type_input_map.set("ammo_%s" % bt.type, bt)


func _on_player_upgraded(_upgrade: Upgrade) -> void:
	recalculate_bullet_types()
	if _upgrade is BulletUpgrade:
		_upgrade.bullet_type.remaining_ammo = _upgrade.bullet_type.default_ammo_amount


func shoot() -> void:
	if shooting_arm.arm_hidden:
		return
	
	if not _has_ammo():
		# TODO: play sound no ammo for this type
		return
	
	AudioManager.play_audio(shoot_audio)
	
	if not BulletManager.infinite_ammo_general and not PlayerManager.current_bullet_type.infinite_ammo:
		PlayerManager.current_bullet_type.remaining_ammo = maxi(PlayerManager.current_bullet_type.remaining_ammo - 1, 0)
	
	var muzzle_pos: Vector3 = muzzle.global_position
	var target: Vector3 = get_aim_direction()
	
	var bullet: Node3D = BulletManager.get_bullet()
	
	bullet.global_position = muzzle_pos
	bullet.global_transform.basis = Basis.looking_at(target)
	
	shooting_arm.shoot()
	bullet_shot.emit(PlayerManager.current_bullet_type, PlayerManager.current_bullet_type.remaining_ammo)
	bullet.fire(target, PlayerManager.current_bullet_type, player)


func set_bullet_type(type: BulletType, from_upgrade: bool = false) -> void:
	if from_upgrade:
		recalculate_bullet_types()

	PlayerManager.current_bullet_type = type
	PlayerManager.current_bullet_type_index = PlayerManager.find_bullet_upgrade_index(type)
	if from_upgrade:
		bullet_type_upgraded.emit(type)
	else:
		bullet_type_changed.emit(type)


func get_aim_direction() -> Vector3:
	var viewport: Viewport = get_viewport()
	var center: Vector2 = viewport.get_visible_rect().size * 0.5
	
	var ray_origin: Vector3 = camera.project_ray_origin(center)
	var ray_direction: Vector3 = camera.project_ray_normal(center)
	var ray_end: Vector3 = ray_origin + ray_direction * max_aim_distance

	var space_state: PhysicsDirectSpaceState3D = camera.get_world_3d().direct_space_state
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.exclude = [player.get_rid()]

	var result: Dictionary = space_state.intersect_ray(query)

	var target_point: Vector3 = result.get("position", ray_end)

	var dir: Vector3 = (target_point - ray_origin).normalized()
	
	return dir.normalized()


func _handle_bullet_type_input(event: InputEvent) -> void:
	var changed: bool = false
	var last_bullet_type: BulletType = PlayerManager.current_bullet_type
	
	if event.is_action_pressed("ammo_previous"):
		_bullet_type_previous()
	elif event.is_action_pressed("ammo_next"):
		_bullet_type_next()
	
	for action: StringName in bullet_type_input_map.keys():
		var bt: BulletType = bullet_type_input_map[action]
		
		if event.is_action_pressed(action) and PlayerManager.has_bullet_upgrade(bt):
			PlayerManager.current_bullet_type = bt
			PlayerManager.current_bullet_type_index = PlayerManager.find_bullet_upgrade_index(bt)
			break
	
	changed = last_bullet_type != PlayerManager.current_bullet_type
	
	if not changed:
		return
	
	bullet_type_changed.emit(PlayerManager.current_bullet_type)


func _bullet_type_previous() -> void:
	var start_index: int = PlayerManager.current_bullet_type_index
	
	while true:
		PlayerManager.current_bullet_type_index -= 1
		if PlayerManager.current_bullet_type_index < 0:
			PlayerManager.current_bullet_type_index = PlayerManager.get_bullet_types().size() - 1
		
		var prev_type: BulletType = PlayerManager.get_bullet_types()[PlayerManager.current_bullet_type_index]
		
		if PlayerManager.current_bullet_type_index == start_index:
			return

		if PlayerManager.has_bullet_upgrade(prev_type):
			set_bullet_type(prev_type)
			return


func _bullet_type_next() -> void:
	var start_index: int = PlayerManager.current_bullet_type_index
	
	while true:
		PlayerManager.current_bullet_type_index = (PlayerManager.current_bullet_type_index + 1) % PlayerManager.get_bullet_types().size()
		var next_type: BulletType = PlayerManager.get_bullet_types()[PlayerManager.current_bullet_type_index]
		
		if PlayerManager.current_bullet_type_index == start_index:
			return
		
		if PlayerManager.has_bullet_upgrade(next_type):
			set_bullet_type(next_type)
			return
