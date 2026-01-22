class_name GrenadeLauncherComponent
extends Node


@export var required_upgrade: Upgrade
@export var launch_force: float = 32.0
@export var launcher_model: Node3D
@export var muzzle: Marker3D
@export var grenade_scene: PackedScene
@export var player: Player
@export var gun: GunComponent
@export var grenade_timer: Timer

var can_fire: bool = true
var anim: AnimationPlayer
var base_pos: Vector3


func _ready() -> void:
	base_pos = launcher_model.position
	grenade_timer.timeout.connect(recover)
	anim = launcher_model.find_child("AnimationPlayer")
	
	if anim:
		anim.animation_finished.connect(_on_animation_finished)
	
	hide_launcher()


func _input(event: InputEvent) -> void:
	if not PlayerManager.has_upgrade(required_upgrade):
		return
	
	if event.is_action_pressed("grenade"):
		fire()


func fire() -> void:
	if not can_fire:
		# TODO: play "no grenade" sound
		return
	
	show_launcher()
	can_fire = false
	
	var grenade: Grenade = grenade_scene.instantiate()
	gun.bullets_node.add_child(grenade)
	grenade.bullets_node = gun.bullets_node
	
	var aim_direction: Vector3 = gun.get_aim_direction()
	var basis: Basis = Basis.looking_at(aim_direction)
	var fire_transform: Transform3D = Transform3D(basis, muzzle.global_position)
	grenade.global_transform = fire_transform
	
	var dir: Vector3 = -fire_transform.basis.z
	dir = dir.normalized()
	
	grenade.apply_impulse(dir * launch_force)
	
	grenade_timer.start()


func recover() -> void:
	can_fire = true


func hide_launcher() -> void:
	var tween: Tween = create_tween()
	var pos: Vector3 = Vector3(0, 0, base_pos.z + 1.0)
	tween.tween_property(launcher_model, "position", base_pos + pos, 0.2)
	await tween.finished


func show_launcher() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(launcher_model, "position", base_pos, 0.2)
	if anim:
		anim.play(&"fire")


func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"fire":
		hide_launcher()
