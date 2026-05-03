class_name WeakPointArea
extends Area3D


const NO_ENERGY_MULTIPLIER: float = 0.0
const ENERGY_MULTIPLIER: float = 3.0
const MIN_PULSE_DURATION: float = 0.001

var _elapsed_time: float = 0.0
var _pulsing: bool = false
var _vulnerable: bool = false
var _mesh_instances: Array[MeshInstance3D] = []

@export_category("Properties")
@export var pulse_duration: float = 1.0
@export var vulnerable: bool = false:
	set(value):
		_set_vulnerable(value)
	get:
		return _vulnerable

@export var enemy: BossBase


func _ready() -> void:
	if not enemy:
		push_warning("WeakPointArea '%s' has no enemy assigned." % name)
		return

	for mesh in enemy.find_children("*", "MeshInstance3D"):
		if mesh is MeshInstance3D:
			_mesh_instances.append(mesh)

	_apply_vulnerability_visuals()


func _process(delta: float) -> void:
	if _pulsing:
		_elapsed_time += delta
		var duration: float = max(pulse_duration, MIN_PULSE_DURATION)
		var phase: float = (_elapsed_time / duration) * TAU
		_elapsed_time = fmod(_elapsed_time, TAU)
		for mesh in _mesh_instances:
			var mat: Material = mesh.get_active_material(0)
			if mat is StandardMaterial3D:
				var emission_strength: float = NO_ENERGY_MULTIPLIER
				if _vulnerable:
					emission_strength = ENERGY_MULTIPLIER * (0.5 + 0.5 * sin(phase))
				mat.emission_energy = emission_strength


func shot(bullet: Bullet) -> void:
	if _vulnerable:
		enemy.health.take_damage(bullet.current_type.get_damage_for_enemy(enemy.enemy_type))


func _set_vulnerable(value: bool) -> void:
	_vulnerable = value
	_pulsing = _vulnerable
	if not _pulsing:
		_elapsed_time = 0.0
	_apply_vulnerability_visuals()


func _apply_vulnerability_visuals() -> void:
	for mesh in _mesh_instances:
		var mat: Material = mesh.get_active_material(0)
		if mat is StandardMaterial3D:
			mat.emission_enabled = _vulnerable
			if not _vulnerable:
				mat.emission_energy = NO_ENERGY_MULTIPLIER
