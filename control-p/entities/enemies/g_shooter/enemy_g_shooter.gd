@tool
class_name EnemyGShooter
extends CharacterBody3D


const DETECTION_RADIUS: float = 10.0
const PARRIED_DAMAGE: float = 10.0


@export_category("Properties")
@export var gravity: float = 10.0

@export_category("References")
@export var base: EnemyBase
@export var animation_player: AnimationPlayer
@export var nav_agent: NavigationAgent3D
@export var shooting_muzzle: Marker3D
@export var knockback_player_area: Area3D
@export var flash_component: FlashComponent



func _func_godot_apply_properties(entity_properties: Dictionary) -> void:
	FuncGodotUtils.apply_properties(entity_properties, base)


func _func_godot_build_complete() -> void:
	FuncGodotUtils.build_complete(get_parent(), base)


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	knockback_player_area.body_entered.connect(_on_knockback_player_area_body_entered)
	base.health.died.connect(_on_health_died)


func _physics_process(_delta: float) -> void:
	if not base or not base.enabled:
		return
	
	if not is_on_floor():
		velocity.y -= gravity


func shoot(type: EnemyBulletType) -> void:
	var muzzle: Marker3D = shooting_muzzle
	var bullet: EnemyBullet = EnemyBulletManager.get_bullet()

	var muzzle_pos: Vector3 = muzzle.global_position
	var target_pos: Vector3 = base.player.gun.camera.global_position - Vector3(0, 0.1, 0)

	if target_pos.y > muzzle_pos.y:
		target_pos.y = muzzle_pos.y

	var direction: Vector3 = (target_pos - muzzle_pos).normalized()

	bullet.set_deferred("global_position", muzzle_pos)
	bullet.set_deferred("global_transform.basis", Basis.looking_at(direction))
	bullet.fire.call_deferred(direction, type)


func enemy_shot(bullet: EnemyBullet) -> void:
	if not bullet.is_reflected:
		return

	base.health.take_damage(PARRIED_DAMAGE * bullet.reflected_damage_multiplier)

	if flash_component:
		flash_component.flash()
	bullet.confirm_hit()


func shot(bullet: Bullet) -> void:
	for rule in base.damage_rules:
		if not rule.bullet_type or rule.bullet_type == bullet.current_type:
			print("Last health: ", base.health.current_health)
			base.health.take_damage(rule.calculate_damage())
			print("Current health: ", base.health.current_health)

	if flash_component:
		flash_component.flash()


func _on_knockback_player_area_body_entered(body: Node) -> void:
	if body is Player:
		body.knockback_from(position, 5.0)
		body.take_damage(7.0)


func is_player_nearby() -> bool:
	if not base.player:
		return false
	var distance: float = global_position.distance_to(base.player.global_position)
	return distance <= DETECTION_RADIUS


func _on_health_died() -> void:
	base.die()
	queue_free()
