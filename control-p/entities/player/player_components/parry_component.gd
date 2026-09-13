class_name ParryComponent
extends Node


@export var needed_upgrade: Upgrade
@export var player: Player
@export var shooting_arm: ShootingArm
@export var gun: GunComponent
@export var parry_flash: ColorRect
@export var parry_arm: Node3D
@export var parry_range: float = 3.0
@export var parry_angle: float = 130.0
@export var parry_window: float = 0.15

var anim: AnimationPlayer
var can_parry: bool = true
var parry_buffer_timer: float = 0.0
var coyote_timer: float = 0.0


func _ready() -> void:
	anim = parry_arm.find_child("AnimationPlayer")
	if anim:
		anim.animation_finished.connect(_on_animation_finished)
	parry_arm.hide()
	parry_flash.hide()


func _input(event: InputEvent) -> void:
	var has_upgrade: bool = PlayerManager.has_upgrade(needed_upgrade)
	if event.is_action_pressed(&"parry") and has_upgrade and can_parry:
		can_parry = false
		parry_arm.show()
		if anim and anim.has_animation(&"parry"):
			anim.play(&"parry")
		shooting_arm.hide_arm()
		parry_buffer_timer = parry_window
		if coyote_timer > 0:
			var nearby_projectiles: Array[EnemyBullet] = check_for_projectiles_in_range(true)
			if not nearby_projectiles.is_empty():
				execute_parry(nearby_projectiles)
	elif event.is_action_pressed(&"parry") and has_upgrade and not can_parry:
		# Play parry too early sound or something here
		pass


func _physics_process(delta: float) -> void:
	if parry_buffer_timer > 0:
		parry_buffer_timer -= delta

		var projectiles: Array[EnemyBullet] = check_for_projectiles_in_range()
		if not projectiles.is_empty():
			execute_parry(projectiles)

	if coyote_timer > 0:
		coyote_timer -= delta


func check_for_projectiles_in_range(only_nearby: bool = false) -> Array[EnemyBullet]:
	var projectiles_in_range: Array[EnemyBullet] = []

	var direction: Vector3 = gun.get_aim_direction()
	for bullet: EnemyBullet in EnemyBulletManager.bullets_node.get_children():
		if bullet is EnemyBullet:
			var to_bullet: Vector3 = bullet.global_position - player.global_position
			var distance: float = to_bullet.length()

			if distance <= parry_range and bullet.current_type and bullet.current_type.reflectable:
				if only_nearby:
					projectiles_in_range.append(bullet)
					continue

				var angle_to_bullet: float = direction.angle_to(to_bullet.normalized()) * 180.0 / PI
				if angle_to_bullet <= parry_angle / 2.0:
					projectiles_in_range.append(bullet)

	return projectiles_in_range


func execute_parry(projectiles: Array[EnemyBullet]) -> void:
	parry_buffer_timer = 0.0
	apply_hitstop(0.1, 0.25)
	for bullet in projectiles:
		var to_bullet: Vector3 = gun.get_aim_direction()
		var reflect_direction: Vector3 = to_bullet.normalized()
		bullet.reflect(reflect_direction, player)


func apply_hitstop(time_scale: float, duration: float) -> void:
	parry_flash.color.a = 0.5
	parry_flash.show()

	Engine.time_scale = time_scale
	await get_tree().create_timer(duration * time_scale).timeout
	get_tree().create_tween().tween_property(
		parry_flash,
		"color:a",
		0.0,
		duration * time_scale
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	Engine.time_scale = 1.0

	parry_flash.hide()


func _on_animation_finished(_anim_name: StringName) -> void:
	parry_arm.hide()
	shooting_arm.show_arm()
	can_parry = true
