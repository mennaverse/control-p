class_name ShootingArm
extends Node3D


const GUN_LAYER = 1 << 19


@export_category("References")
@export var player: CharacterBody3D
@export var gun: GunComponent
@export var models: Dictionary[GameEnums.BulletTypes, Node3D] = {}
@export_category("Gun Bobbing")
@export var bob_enabled: bool = true
@export var bob_amplitude: Vector2 = Vector2(0.01, 0.02)
@export var bob_speed: float = 6.0
@export var bob_return_speed: float = 12.0

var bob_time := 0.0
var base_pos: Vector3
var arm_hidden: bool = false
var current_model: Node3D
var anim: AnimationPlayer


func _ready() -> void:
	for model: Node3D in models.values():
		for mesh in model.find_children("*", "MeshInstance3D"):
			if mesh is MeshInstance3D:
				mesh.layers = GUN_LAYER
	
	change_arm(gun.current_ammo, false)
	base_pos = position
	anim.play(&"idle")
	anim.animation_finished.connect(_on_animation_finished)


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


func change_arm(bullet_type: GameEnums.BulletTypes, await_animations: bool = true) -> void:
	if await_animations:
		await hide_arm()
	
	for model: Node3D in models.values():
		model.hide()
	
	current_model = models[bullet_type]
	current_model.show()
	anim = current_model.get_node_or_null("AnimationPlayer")
	
	if await_animations:
		show_arm()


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
	anim.play(&"idle")


func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == "shoot":
		anim.play(&"idle")
