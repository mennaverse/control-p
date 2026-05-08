class_name Missile
extends Node3D


@export_category("Missile Properties")
@export var direct_damage: float = 20.0
@export var explosion_damage_multiplier: float = 0.8
@export var speed: float = 15.0

@export_category("References")
@export var model: Node3D
@export var animation_player: AnimationPlayer
@export var direct_area: Area3D
@export var explosion_area: Area3D
@export var explosion_decal: Decal

@export_category("Missile Behavior")
@export var parabolic: bool = false
@export var parabolic_amplitude: float = 2.0

var _target_position: Vector3 = Vector3.ZERO
var _time_elapsed: float = 0.0
var _direct_hit_player: bool = false


func _ready() -> void:
	direct_area.body_entered.connect(_on_direct_area_body_entered)
	explosion_area.body_entered.connect(_on_explosion_area_body_entered)
	if animation_player.has_animation(&"explosion_decal"):
		animation_player.play(&"explosion_decal")


func _process(delta: float) -> void:
	if parabolic:
		_time_elapsed += delta
		var height: float = 5.0 + sin(_time_elapsed * 2.0) * parabolic_amplitude
		var direction: Vector3 = global_position.direction_to(_target_position)
		global_position += direction * speed * delta
		global_position.y += height * delta
		_time_elapsed = fmod(_time_elapsed, PI)
		look_at(global_position + direction)
	else:
		var direction: Vector3 = global_position.direction_to(_target_position)
		global_position += direction * speed * delta
		look_at(global_position + direction)


func set_target_position(pos: Vector3) -> void:
	var state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var from: Vector3 = pos
	var to: Vector3 = pos - Vector3.UP * 10.0
	var exclude: Array = [direct_area.get_rid(), explosion_area.get_rid()]

	var parameters: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to)
	parameters.exclude = exclude

	var result: Dictionary = state.intersect_ray(parameters)
	if result:
		_target_position = result.position
		explosion_decal.global_position = result.position + Vector3.UP
	else:
		_target_position = pos
		explosion_decal.global_position = pos + Vector3.UP


func _disappear() -> void:
	set_process(false)
	model.hide()
	explosion_area.monitoring = not _direct_hit_player


func _free() -> void:
	queue_free()


func _on_direct_area_body_entered(body: Node3D) -> void:
	if body is EnemyBase or body is BossBase:
		return

	if body is Player:
		body.take_damage(direct_damage)
		body.knockback_from(global_position, 15.0)
		_direct_hit_player = true
		if animation_player.has_animation(&"explosion"):
			animation_player.play(&"explosion")
			await animation_player.animation_finished
		_disappear()
		_free()
		return

	if animation_player.has_animation(&"explosion"):
		animation_player.play(&"explosion")
		await animation_player.animation_finished
		_disappear()
		_free()
	else:
		_disappear()
		_free()


func _on_explosion_area_body_entered(body: Node3D) -> void:
	if body is Player:
		body.take_damage(direct_damage * explosion_damage_multiplier)
		body.knockback_from(global_position, 10.0)
