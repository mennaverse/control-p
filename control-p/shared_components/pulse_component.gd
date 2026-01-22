class_name PulseComponent
extends Node


@export_category("References")
@export var transparency: TransparencyComponent
@export var target_model: TargetModelComponent

@export_category("Pulse Settings")
@export var enabled: bool = false
@export var pulse_speed: float = 1.5
@export var pulse_intensity: float = 0.5
@export var min_value: float = 0.7
@export var max_value: float = 0.9

@export_category("Effects")
@export var affect_transparency: bool = true
@export var affect_emission: bool = false
@export var affect_scale: bool = false

var _time: float = 0.0


func _process(delta: float) -> void:
	if not enabled:
		return
	
	_time = wrapf(_time + delta * pulse_speed, 0.0, TAU)
	
	var pulse: float = pow(abs(sin(_time)), 1.5)

	var value: float = lerpf(min_value, max_value, pulse)
	
	for t in target_model.targets:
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


func start() -> void:
	enabled = true
	transparency.disable()


func stop(reset: bool = true) -> void:
	enabled = false
	
	if reset:
		for t in target_model.targets:
			transparency.enable()
			t.transparency = 0.0
			t.scale = Vector3.ONE
