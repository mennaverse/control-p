class_name ShootingArm
extends Node3D


const GUN_LAYER: int = 1 << 19


@export_category("References")
@export var player: CharacterBody3D
@export var gun: GunComponent
@export var models: Dictionary[Bullet.Types, Node3D] = {}
@export_category("Gun Bobbing")
@export var bob_enabled: bool = true
@export var bob_amplitude: Vector2 = Vector2(0.01, 0.02)
@export var bob_speed: float = 6.0
@export var bob_return_speed: float = 12.0

var skeleton: Skeleton3D
var bob_time: float = 0.0
var base_pos: Vector3
var arm_hidden: bool = false
var current_model: Node3D
var anim: AnimationPlayer


func _ready() -> void:
	for model: Node3D in models.values():
		for mesh in model.find_children("*", "MeshInstance3D"):
			if mesh is MeshInstance3D:
				mesh.layers = GUN_LAYER
	
	base_pos = position
	change_arm(&"idle", PlayerManager.current_arm, false)
	gun.bullet_type_upgraded.connect(change_arm_from_upgraded)


func _process(delta: float) -> void:
	if arm_hidden:
		return
	
	var is_moving: bool = (
			Input.is_action_pressed("move_forward")
			or Input.is_action_pressed("move_back")
			or Input.is_action_pressed("move_left")
			or Input.is_action_pressed("move_right")
	) and player.is_on_floor()
	
	if is_moving:
		bob_time = fmod(bob_time + delta * bob_speed, TAU)
		
		var offset: Vector3 = Vector3(
			sin(bob_time) * bob_amplitude.x,
			abs(cos(bob_time)) * bob_amplitude.y,
			0
		)
		
		position = position.lerp(base_pos + offset, delta * bob_return_speed)
	else:
		bob_time = 0.0
		position = position.lerp(
			base_pos, delta * bob_return_speed
		)


func change_arm_from_upgraded(bullet_type: Bullet.Types) -> void:
	change_arm(&"picked_up", bullet_type)


func change_arm_from_changed(bullet_type: Bullet.Types) -> void:
	change_arm(&"idle", bullet_type)


func change_arm(
		enter_animation: StringName,
		bullet_type: Bullet.Types,
		await_animations: bool = true,
) -> void:
	if await_animations:
		await hide_arm()
	
	for model: Node3D in models.values():
		model.hide()
	
	current_model = models[bullet_type]
	current_model.show()
	
	if anim:
		anim.stop()
	
	skeleton = current_model.find_child("Skeleton3D")
	anim = current_model.get_node_or_null("AnimationPlayer")
	
	if not anim.animation_finished.is_connected(_on_animation_finished):
		anim.animation_finished.connect(_on_animation_finished)
	
	if await_animations:
		show_arm()
	
	if anim and anim.has_animation(enter_animation):
		anim.play(enter_animation)
	elif anim and anim.has_animation(&"idle"):
		anim.play(&"idle")


func shoot() -> void:
	anim.play(&"shoot")


func hide_arm() -> void:
	arm_hidden = true
	var tween: Tween = create_tween()
	var pos: Vector3 = Vector3(base_pos.x + 1.0, 0, 0)
	tween.tween_property(self, "position", base_pos + pos, 0.2)
	await tween.finished


func show_arm() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "position", base_pos, 0.2)
	arm_hidden = false


func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"shoot":
		anim.play(&"idle")
	elif anim_name == &"picked_up":
		await hide_arm()
		anim.play(&"idle")
		show_arm()
