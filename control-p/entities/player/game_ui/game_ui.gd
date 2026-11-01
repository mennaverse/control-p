class_name GameUI
extends Control


const CROSSED_CROSSHAIR_DURATION: float = 0.3


@export var boss_health_container_scene: PackedScene
@export var restart_threshold: float = 1.0
@export var ammo_containers: Array[AmmoContainer] = []
@export var crossed_crosshair_rect: Control
@export var bosses_health_container: Control
@export var integrity_label: Label
@export var health_bar_fill: ColorRect
@export var health_bar_ghost: ColorRect
@export var interaction_container: Control
@export var cannot_use_reason_container: Control
@export var pause_container: PauseContainer
@export var checkpoint_reached_container: CheckpointReachedContainer
@export var dash_indicator_bar: TextureProgressBar

var max_health: float
var shader_health: float = 1.0:
	set(value):
		shader_health = value
		health_bar_fill.set_instance_shader_parameter("health", value)
var shader_damage: float = 1.0:
	set(value):
		shader_damage = value
		health_bar_ghost.set_instance_shader_parameter("health", value)

var _last_health: float = 0.0
var _current_boss_containers: Array[BossHealthContainer] = []
var _cannot_use_reason_label: RichTextLabel
var _crossed_crosshair_tween: Tween


func _ready() -> void:
	PlayerManager.enemy_hit.connect(_on_enemy_hit)
	PlayerManager.checkpoint_reached.connect(_on_checkpoint_reached)
	PlayerManager.boss_entered.connect(_on_boss_entered)
	PlayerManager.boss_died.connect(_on_boss_died)
	PlayerManager.upgraded.connect(_on_upgraded)
	crossed_crosshair_rect.visible = false
	interaction_container.visible = false
	pause_container.disappear()
	_last_health = max_health
	update_ammo_blackouts.call_deferred()

	_cannot_use_reason_label = cannot_use_reason_container.find_child("RichTextLabel") as RichTextLabel
	hide_cannot_use()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		var is_paused: bool = pause_container.visible
		if is_paused:
			pause_container.disappear()
		else:
			pause_container.appear()


func set_dash_indicator(value: float) -> void:
	dash_indicator_bar.value = value


func set_health(health: float) -> void:
	var last_percentage: float = _last_health / max_health
	var current_percentage: float = health / max_health

	var tween: Tween = create_tween().set_parallel(true)

	tween.tween_method(_update_integrity_label, last_percentage, current_percentage, 0.15)
	
	tween.tween_property(
		self,
		"shader_health",
		current_percentage,
		0.15
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(
		self,
		"shader_damage",
		current_percentage,
		0.5
	).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)


func acquire_ammo(bullet_type: BulletType, amount: int) -> void:
	for ac in ammo_containers:
		if ac.bullet_type == bullet_type:
			ac.acquire_ammo(amount)
			return


func set_ammo(bullet_type: BulletType, amount: int) -> void:
	for ac in ammo_containers:
		if ac.bullet_type == bullet_type:
			ac.set_ammo(amount)
			return


func update_ammo_blackouts() -> void:
	for ammo_container in ammo_containers:
		if PlayerManager.has_bullet_upgrade(ammo_container.bullet_type) and not ammo_container.player_has_bullet_upgrade:
			ammo_container.set_blackout_visible(false)


func _on_upgraded(_upgrade: Upgrade) -> void:
	update_ammo_blackouts()


func set_bullet_type(bullet_type: BulletType) -> void:
	var upgrade: BulletUpgrade = PlayerManager.find_bullet_upgrade(bullet_type)
	if not upgrade:
		return

	for ammo_container in ammo_containers:
		if ammo_container.bullet_type == bullet_type:
			ammo_container.set_selected(true)
		else:
			ammo_container.set_selected(false)	


func hit_enemy() -> void:
	if _crossed_crosshair_tween:
		_crossed_crosshair_tween.kill()

	crossed_crosshair_rect.visible = true
	crossed_crosshair_rect.modulate.a = 1.0

	_crossed_crosshair_tween = create_tween()

	_crossed_crosshair_tween.tween_property(
		crossed_crosshair_rect,
		"modulate:a",
		0.0,
		CROSSED_CROSSHAIR_DURATION #* 0.5
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_delay(CROSSED_CROSSHAIR_DURATION * 0.5)

	_crossed_crosshair_tween \
		.tween_callback(crossed_crosshair_rect.hide) \
		.set_delay(CROSSED_CROSSHAIR_DURATION + (CROSSED_CROSSHAIR_DURATION * 0.5))


func show_death_screen() -> void:
	if DeathScreen.pressed_restart_early:
		return
	DeathScreen.close(true)
	get_tree().paused = true


func show_cannot_use(reason: String) -> void:
	cannot_use_reason_container.visible = true
	_cannot_use_reason_label.text = reason


func hide_cannot_use() -> void:
	cannot_use_reason_container.visible = false
	_cannot_use_reason_label.text = ""


func set_interaction_visible(_collider: Node3D, _visible: bool) -> void:
	interaction_container.visible = _visible


func _update_integrity_label(percentage: float) -> void:
	integrity_label.text = str(round(percentage * 100)) + "%"


func _on_enemy_hit() -> void:
	hit_enemy()


func _on_checkpoint_reached(_checkpoint: Checkpoint) -> void:
	checkpoint_reached_container.appear()


func _on_boss_entered(bosses: Array[BossBase]) -> void:
	for boss in bosses:
		var boss_container: BossHealthContainer = boss_health_container_scene.instantiate()
		bosses_health_container.add_child(boss_container)
		_current_boss_containers.append(boss_container)
		boss_container.setup(boss)

	bosses_health_container.visible = true
	bosses_health_container.offset_transform_position_ratio = Vector2(0.0, -1.0)

	var tween: Tween = create_tween()
	tween.tween_property(
		bosses_health_container,
		"offset_transform_position_ratio",
		Vector2(0.0, 0.0),
		0.5
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _on_boss_died(boss: BossBase) -> void:
	for boss_container in _current_boss_containers:
		if boss_container.boss == boss:
			boss_container.queue_free()
			_current_boss_containers.erase(boss_container)
			return
