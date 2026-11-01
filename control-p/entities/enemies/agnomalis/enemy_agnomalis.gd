@tool
class_name EnemyAgnomalis
extends Node3D


const PARRIED_DAMAGE: float = 10.0

@export_category("Properties")
@export var knockback_force: float = 8.0
@export var touch_damage: float = 5.0

@export_category("References")
@export var base: EnemyBase
@export var animation_player: AnimationPlayer
@export var area: Area3D
@export var shooting_muzzle: Marker3D
@export var flash_component: FlashComponent
@export var shake_component: ShakeComponent
@export var die_particle: DieParticle
@export var status_effect: StatusEffectComponent

var vulnerable: bool = false
var stream: AudioStreamPlayer3D
var _hit_sound: AudioReference


func _func_godot_apply_properties(entity_properties: Dictionary) -> void:
	FuncGodotUtils.apply_properties(entity_properties, base)


func _func_godot_build_complete() -> void:
	FuncGodotUtils.build_complete(get_parent(), base)


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	area.body_entered.connect(_on_body_entered)
	base.health.died.connect(_on_health_died)
	base.health.took_damage.connect(_on_health_took_damage)
	_hit_sound = AudioReferences.get_audio(
		AudioPath.ENEMY,
		AudioPath.HIT
	)


func shot(bullet: Bullet) -> bool:
	if vulnerable:
		var damage_amount: float = 0.0
		for rule in base.damage_rules:
			if not rule.bullet_type or rule.bullet_type == bullet.current_type:
				damage_amount += rule.calculate_damage()

		if status_effect and bullet.current_type in PlayerManager.status_effects.keys():
			var type: StatusEffectType = PlayerManager.status_effects[bullet.current_type]
			status_effect.apply(type.name)

		base.health.take_damage(damage_amount, {"bullet": bullet})
	else:
		bullet.bounce(self)
		return false

	return true


func enemy_shot(bullet: EnemyBullet) -> void:
	if not bullet.is_reflected:
		return

	base.health.take_damage(PARRIED_DAMAGE * bullet.reflected_damage_multiplier)

	bullet.confirm_hit()


func shoot(bullet_type: EnemyBulletType) -> void:
	var muzzle: Marker3D = shooting_muzzle
	var bullet: EnemyBullet = EnemyBulletManager.get_bullet()

	var muzzle_pos: Vector3 = muzzle.global_position
	var target_pos: Vector3 = base.player.gun.camera.global_position - Vector3(0, 0.1, 0)

	var direction: Vector3 = (target_pos - muzzle_pos).normalized()

	var shooting_audio: AudioReference = AudioReferences.get_audio_by_path(bullet_type.shooting_audio)
	if shooting_audio:
		AudioManager.play_audio_3d(
				shooting_audio,
				global_position
		)

	bullet.set_deferred("global_position", muzzle_pos)
	bullet.set_deferred("global_transform.basis", Basis.looking_at(direction))
	bullet.fire.call_deferred(direction, bullet_type)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		body.take_damage(
			int(
				DifficultyManager.multiply(
					DifficultyManager.ENEMY_TOUCH_DAMAGE,
					touch_damage
				)
			)
		)

		body.knockback_from(global_position, knockback_force)


func _on_health_took_damage(amount: float, meta: Dictionary) -> void:
	if flash_component:
		flash_component.flash()

	if shake_component:
		shake_component.shake()

	if meta.has("bullet"):
		var bullet: Bullet = meta["bullet"]
		base.show_damage_label(bullet.global_position, amount)
	else:
		base.show_damage_label(global_position, amount)

	AudioManager.play_audio_3d(_hit_sound, global_position)


func _on_health_died() -> void:
	if die_particle:
		die_particle.reparent(_get_die_particle_parent())
		die_particle.play()
	base.die()

	if stream:
		AudioManager.stop_audio_3d(stream)

	queue_free()


func _get_die_particle_parent() -> Node:
	var parent: Node = get_parent()
	if parent is EnemyGroup and parent.get_parent():
		return parent.get_parent()
	return parent
