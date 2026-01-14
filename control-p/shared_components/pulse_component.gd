class_name PulseComponent
extends Node


@export_category("Pulse Settings")
@export var enabled: bool = false
@export var pulse_speed: float = 1.5
@export var pulse_intensity: float = 0.5
@export var min_value: float = 0.7
@export var max_value: float = 0.9

@export_category("Targets")
@export var target_nodes: Array[NodePath]
@export var affect_transparency: bool = true
@export var affect_emission: bool = false
@export var affect_scale: bool = false

var _time: float = 0.0
var _targets: Array[MeshInstance3D] = []


func _ready() -> void:
	for path in target_nodes:
		var node := get_node_or_null(path)
		if node and node is Node3D:
			_targets.append_array(node.find_children("*", "MeshInstance3D"))
	
	for t in _targets:
		if t is MeshInstance3D:
			var mat: Material = t.get_active_material(0)
			if mat:
				t.set_surface_override_material(0, mat.duplicate())


func _process(delta: float) -> void:
	if not enabled:
		return
	
	_time = wrapf(_time + delta * pulse_speed, 0.0, TAU)
	
	#var pulse: float = sin(_time) * 0.5 + 0.5
	#pulse = lerpf(0.5, 1.0, pulse * pulse_intensity)
	var pulse: float = pow(abs(sin(_time)), 1.5)

	var value: float = lerpf(min_value, max_value, pulse)
	
	for t in _targets:
		_apply_pulse(t, value)


func _apply_pulse(target: Node3D, value: float) -> void:
	if affect_transparency:
		target.transparency = value
	
	if affect_scale:
		target.scale = Vector3.ONE * lerp(0.95, 1.05, value)
	
	if affect_emission and target is MeshInstance3D:
		var mat: Material = target.get_active_material(0)
		if mat is StandardMaterial3D:
			mat.emission_enabled = true
			mat.emission_energy_multiplier = lerpf(0.5, 2.0, value)


func set_material_transparent(transparent: bool) -> void:
	for t in _targets:
		var mat: Material = t.get_surface_override_material(0)
		if mat is StandardMaterial3D:
			if transparent:
				mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				t.transparency = 0.65
			else:
				mat.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
				t.transparency = 0.0


func start() -> void:
	enabled = true
	set_material_transparent(true)


func stop(reset: bool = true) -> void:
	enabled = false
	
	if reset:
		for t in _targets:
			set_material_transparent(false)
			t.transparency = 0.0
			t.scale = Vector3.ONE
