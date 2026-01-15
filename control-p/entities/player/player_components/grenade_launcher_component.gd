class_name GrenadeLauncherComponent
extends Node


@export var has_grenade_launcher: bool = false
@export var launch_force: float = 18.0
@export var player: Player
@export var grenade_scene: PackedScene
@export var gun: GunComponent
@export var grenade_timer: Timer

var can_fire: bool = true


func _ready() -> void:
	grenade_timer.timeout.connect(recover)


func _input(event: InputEvent) -> void:
	if not has_grenade_launcher:
		return
	
	if event.is_action_pressed("grenade"):
		fire()


func fire() -> void:
	if not can_fire:
		return
	
	can_fire = false
	
	var grenade: Grenade = grenade_scene.instantiate()
	gun.bullets_node.add_child(grenade)
	
	var normals: Vector3 = gun.get_aim_direction()
	grenade.global_transform.origin = normals
	
	grenade.apply_impulse(normals * launch_force)
	
	grenade_timer.start()


func recover() -> void:
	can_fire = true
