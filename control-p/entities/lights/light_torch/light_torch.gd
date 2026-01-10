extends OmniLight3D

@export var light: OmniLight3D
@export var base_energy: float = 10.0
@export var flicker_strength: float = 2.5
@export var speed: float = 6.0

var t: float = randf() * 100.0


func _process(delta: float) -> void:
	t += delta * speed
	var noise: float = sin(t) * 0.5 + sin(t * 1.7) * 0.3
	light.light_energy = base_energy + noise * flicker_strength
