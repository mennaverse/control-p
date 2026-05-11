@tool
class_name EnemyBase
extends CharacterBody3D


@export_category("Properties")
@export var initial_state: StringName = &"idle"

@export_category("Actions")
@export_tool_button("Setup State Map", "Callable")
var setup_state_map_button: Callable = _setup_state_map

@export_category("Settings")
@export var order: int
@export var shooting_muzzles: Node3D

@export_category("References")
@export var enemy_type: EnemyType
@export var model: Node3D
@export var collision: CollisionShape3D
@export var nav_agent_path: NodePath
@export var nav_agent: NavigationAgent3D
@export var health: HealthComponent
@export var status_effect: StatusEffectComponent
@export var state_machine: EnemyStateMachine
@export var appear_particles: GPUParticles3D
@export var appear_timer: Timer
@export var state_map: Dictionary[StringName, EnemyStateNode] = {}

var blackboard: Dictionary = {}
var animation_player: AnimationPlayer
var player: Player
var enabled: bool = false:
	set(value):
		enabled = value
		collision.disabled = not value
		if value:
			_try_acquire_player()
			change_state(initial_state)
			show()
		else:
			hide()

var _shoot_fire_timer: float = 0.0
var _shoot_muzzle_container: Node3D
var _shoot_muzzles: Array[Node3D] = []
var _shoot_current_muzzle_index: int = 0


func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		return
	
	nav_agent = get_node_or_null(nav_agent_path)
	
	if (
			get_parent() is EnemyGroup
			or get_parent() is FuncGodotMap
			or get_tree().root == self
	):
		return
	
	if get_parent() is Node3D:
		var parent: Node3D = get_parent()
		parent.set_script(EnemyGroup)
		if parent is EnemyGroup:
			parent._ready()


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	animation_player = model.find_child("AnimationPlayer")
	appear_timer.timeout.connect(_on_appear_timer_timeout)
	health.died.connect(_on_death)
	set_deferred("enabled", true)


func change_state(state: StringName) -> void:
	state_machine.change_state(state)


func _on_death() -> void:
	enabled = false
	queue_free()


func enemy_shot(bullet: EnemyBullet) -> void:
	if not bullet.is_reflected:
		return

	var damage_rules: Array[BulletDamageRule] = bullet.current_type.damage_rules.filter(
		func(r: BulletDamageRule) -> bool:
			return r.enemy_type == null or r.enemy_type == enemy_type
	)

	for rule in damage_rules:
		health.take_damage(rule.calculate_damage() * bullet.reflected_damage_multiplier)

	bullet.confirm_hit()


func shot(bullet: Bullet) -> void:
	health.take_damage(bullet.current_type.get_damage_for_enemy(enemy_type))


func _try_acquire_player() -> void:
	if player:
		return

	var p: Player = get_tree().get_first_node_in_group(&"player")

	if p:
		player = p


func _on_appear_timer_timeout() -> void:
	enabled = true
	appear_particles.restart()


func _enter_shooting() -> void:
	if not _shoot_muzzle_container and shooting_muzzles:
		_shoot_muzzle_container = shooting_muzzles
		for muzzle in _shoot_muzzle_container.get_children():
			if muzzle is Node3D:
				_shoot_muzzles.append(muzzle)


func _process_shooting(delta: float, properties_get: Callable) -> void:
	if not player:
		return

	if not _shoot_muzzle_container:
		return

	var properties: Dictionary[String, Variant] = properties_get.call()

	var target_pos: Vector3 = player.global_position
	if not properties.get("follow_y", false):
		target_pos.y = global_position.y

	_shoot_muzzle_container.look_at(target_pos)

	_shoot_fire_timer += delta
	if _shoot_fire_timer >= properties.get("fire_rate", 1.0):
		_shoot_fire_timer = 0.0
		if is_player_nearby():
			_shoot(properties)
		else:
			change_state(&"idle")


func _exit_shooting() -> void:
	_shoot_fire_timer = 0.0


func _shoot(properties: Dictionary[String, Variant]) -> void:
	if _shoot_muzzles.is_empty():
		return

	var muzzles_to_shoot: Array[Node3D] = []
	if properties.get("fire_all_at_once", false):
		for muzzle in _shoot_muzzles:
			muzzles_to_shoot.append(muzzle)
	else:
		var muzzle: Node3D = _shoot_muzzles[_shoot_current_muzzle_index]
		_shoot_current_muzzle_index = (_shoot_current_muzzle_index + 1) % _shoot_muzzles.size()

		muzzles_to_shoot.append(muzzle)

	var bullet: EnemyBullet = EnemyBulletManager.get_bullet()

	for muzzle in muzzles_to_shoot:
		var muzzle_pos: Vector3 = muzzle.global_position
		var target_pos: Vector3 = player.gun.camera.global_position - Vector3(0, 0.1, 0)

		if not properties.get("follow_y", false):
			target_pos.y = muzzle_pos.y

		var direction: Vector3 = (target_pos - muzzle_pos).normalized()

		bullet.set_deferred("global_position", muzzle_pos)
		bullet.set_deferred("global_transform.basis", Basis.looking_at(direction))
		bullet.fire.call_deferred(direction, properties.get("bullet_type", null))


func is_player_nearby() -> bool:
	if not player:
		return false
	var distance: float = global_position.distance_to(player.global_position)
	return distance <= enemy_type.detection_radius


func _setup_state_map() -> void:
	state_map.clear()
	for state in state_machine.get_children():
		if state is EnemyStateNode:
			print("Setting up state: ", state.state_resource.name)
			state_map[state.state_resource.name] = state

	print("State map for ", name, " set up.")
	notify_property_list_changed()
