class_name WeakPointArea
extends Area3D


const NO_ENERGY_MULTIPLIER: float = 0.0
const ENERGY_MULTIPLIER: float = 3.0

var _elapsed_time: float = 0.0
var _pulsing: bool = false
var _mesh_instances: Array[MeshInstance3D] = []

@export_category("Properties")
@export var available_hits: int = 0
@export var pulse_duration: float = 1.0
@export var vulnerable: bool = false:
	set(value):
		vulnerable = value
		for mesh in _mesh_instances:
			mesh.visible = vulnerable
			_pulsing = vulnerable
			var mat: Material = mesh.get_active_material(0)
			if mat is StandardMaterial3D:
				mat.emission_enabled = vulnerable

@export var enemy: BossBase


func _ready() -> void:
	for mesh in enemy.find_children("*", "MeshInstance3D"):
		if mesh is MeshInstance3D:
			_mesh_instances.append(mesh)


func _process(delta: float) -> void:
	if _pulsing:
		_elapsed_time += delta
		_elapsed_time = fmod(_elapsed_time, TAU)
		for mesh in _mesh_instances:
			var mat: Material = mesh.get_active_material(0)
			if mat is StandardMaterial3D:
				var emission_strength: float = NO_ENERGY_MULTIPLIER
				if vulnerable:
					emission_strength = ENERGY_MULTIPLIER * (0.5 + 0.5 * sin((_elapsed_time * 1000.0) / 200.0))
				mat.emission_energy = emission_strength


func shot(bullet: Bullet) -> void:
	if vulnerable:
		enemy.health.take_damage(bullet.current_type.get_damage_for_enemy(enemy.enemy_type))
