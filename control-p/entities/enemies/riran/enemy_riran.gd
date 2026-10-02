@tool
class_name EnemyRiran
extends CharacterBody3D


const PARRIED_DAMAGE: float = 10.0

@export_category("Properties")
@export var gravity: float = 1.0

@export_category("References")
@export var base: EnemyBase
@export var animation_player: AnimationPlayer
@export var nav_agent: NavigationAgent3D
@export var shooting_muzzle: Marker3D
@export var knockback_player_area: Area3D
@export var flash_component: FlashComponent
@export var die_particle: DieParticle


func _func_godot_apply_properties(entity_properties: Dictionary) -> void:
	FuncGodotUtils.apply_properties(entity_properties, base)


func _func_godot_build_complete() -> void:
	FuncGodotUtils.build_complete(get_parent(), base)


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	knockback_player_area.body_entered.connect(_on_knockback_player_area_body_entered)
	base.health.died.connect(_on_health_died)


func enemy_shot(bullet: EnemyBullet) -> void:
	if not bullet.is_reflected:
		return

	base.health.take_damage(PARRIED_DAMAGE * bullet.reflected_damage_multiplier)

	if flash_component:
		flash_component.flash()
	bullet.confirm_hit()


func update_fall() -> void:
	if is_on_floor():
		velocity = Vector3.ZERO
	else:
		velocity.y -= gravity


func shot(bullet: Bullet) -> void:
	for rule in base.damage_rules:
		if not rule.bullet_type or rule.bullet_type == bullet.current_type:
			base.health.take_damage(rule.calculate_damage())

	if flash_component:
		flash_component.flash()


func _on_knockback_player_area_body_entered(body: Node) -> void:
	if body is Player:
		body.knockback_from(position, 5.0)
		body.take_damage(7.0)


func _on_health_died() -> void:
	if die_particle:
		die_particle.reparent(_get_die_particle_parent())
		die_particle.play()
	base.die()
	queue_free()


func _get_die_particle_parent() -> Node:
	var parent: Node = get_parent()
	if parent is EnemyGroup and parent.get_parent():
		return parent.get_parent()
	return parent
