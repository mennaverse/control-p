class_name WeakPointArea
extends Area3D


const NO_ENERGY_MULTIPLIER: float = 0.0
const ENERGY_MULTIPLIER: float = 0.5
const MIN_PULSE_DURATION: float = 0.001

@export_category("Properties")
@export var min_energy_multiplier: float = 0.0
@export var max_energy_multiplier: float = 3.0
@export var wave_amplitude: float = 1.5
@export var pulse_duration: float = 1.0
@export var vulnerable: bool = false:
	set(value):
		vulnerable = value
		_set_vulnerable(value)
	get:
		return _vulnerable

@export var enemy: BossBase

var _elapsed_time: float = 0.0
var _pulsing: bool = false
var _vulnerable: bool = false
var _mesh_instances: Array[MeshInstance3D] = []
var _materials: Array[StandardMaterial3D] = []
var _hit_sound: AudioReference


func _ready() -> void:
	if not enemy:
		push_warning("WeakPointArea '%s' has no enemy assigned." % name)
		return

	for mesh in enemy.object.find_children("*", "MeshInstance3D"):
		if mesh is MeshInstance3D:
			_mesh_instances.append(mesh)
			var mat: Material = mesh.get_active_material(0)
			if mat is StandardMaterial3D:
				_materials.append(mat)

	_hit_sound = AudioReferences.get_audio(
		AudioPath.ENEMY,
		AudioPath.HIT
	)

	_apply_vulnerability_visuals()


func _process(delta: float) -> void:
	if _pulsing:
		_elapsed_time += delta
		var duration: float = maxf(pulse_duration, MIN_PULSE_DURATION)
		var phase: float = (_elapsed_time / duration) * TAU
		var normalized_sin: float = (sin(phase) + 1.0) / 2.0
		_elapsed_time = fmod(_elapsed_time, TAU)
		for mat in _materials:
			mat.emission_energy = (
					min_energy_multiplier
					+ (max_energy_multiplier - min_energy_multiplier)
					* (wave_amplitude * normalized_sin)
			)


func shot(bullet: Bullet) -> bool:
	if not _vulnerable:
		return false

	var damage_amount: float = bullet.current_type.damage_base

	enemy.health.take_damage(damage_amount)
	enemy.show_damage_label(bullet, damage_amount)

	PlayerManager.boss_damage.emit(enemy, enemy.health.current_health)
	AudioManager.play_audio_3d(_hit_sound, global_position)

	enemy.shake()

	if (
			enemy.health.current_health <= enemy.health.max_health / enemy.phases
			and enemy.blackboard.get("phase", 1) == 1
	):
		enemy.blackboard.set("phase", 2)
		enemy.change_phase(2)

	return true


func enemy_shot(bullet: EnemyBullet) -> void:
	if not bullet.is_reflected and not _vulnerable:
		return

	enemy.health.take_damage(bullet.current_type.damage * bullet.reflected_damage_multiplier)

	enemy.shake()

	bullet.confirm_hit()


func _set_vulnerable(value: bool) -> void:
	_vulnerable = value
	_pulsing = _vulnerable
	if not _pulsing:
		_elapsed_time = 0.0
	_apply_vulnerability_visuals()


func _apply_vulnerability_visuals() -> void:
	for mat in _materials:
		mat.emission_enabled = _vulnerable
		if not _vulnerable:
			mat.emission_energy = NO_ENERGY_MULTIPLIER
