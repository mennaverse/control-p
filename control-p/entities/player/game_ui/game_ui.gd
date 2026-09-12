class_name GameUI
extends Control


@export var restart_threshold: float = 1.0
@export var ammo_containers: Array[AmmoContainer] = []
@export var health_bar_fill: ColorRect
@export var health_bar_ghost: ColorRect

var shader_health: float = 1.0:
	set(value):
		shader_health = value
		health_bar_fill.material.set_shader_parameter("health", value)
var shader_damage: float = 1.0:
	set(value):
		shader_damage = value
		health_bar_ghost.material.set_shader_parameter("health", value)
var max_health: float

var _restart_timer: float = 0.0
var _restart_checkpoint: bool = false


func _ready() -> void:
	set_process(false)


func _process(delta: float) -> void:
	if Input.is_action_pressed("restart_checkpoint"):
		_restart_checkpoint = true
		_restart_timer += delta
	elif Input.is_action_pressed("restart_map"):
		_restart_checkpoint = false
		_restart_timer += delta
	else:
		_restart_timer = 0.0

	if _restart_timer >= restart_threshold:
		PlayerManager.should_spawn_at_checkpoint = _restart_checkpoint

		get_tree().paused = false
		LevelManager.reload_level()
		set_process(false)


func set_health(health: float) -> void:
	var tween: Tween = get_tree().create_tween().set_parallel(true)
	
	tween.tween_property(
		self,
		"shader_health",
		health / max_health,
		0.15
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(
		self,
		"shader_damage",
		health / max_health,
		0.5
	).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)


func set_ammo(bullet_type: BulletType, amount: int) -> void:
	for ac in ammo_containers:
		if ac.bullet_type == bullet_type:
			ac.set_ammo(amount)
			return


func set_bullet_type(bullet_type: BulletType) -> void:
	var idx: int = BulletManager.types.find(bullet_type)
	for ammo_container in ammo_containers:
		ammo_container.set_selected(false)	

	ammo_containers[idx].set_selected(true)
	ammo_containers[idx].set_ammo(bullet_type.remaining_ammo)


func show_death_screen() -> void:
	DeathScreen.close()
	get_tree().paused = true
