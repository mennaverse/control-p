@tool
class_name ScreenShaker
extends Node3D


@export var receivers: String = "shaker_first_encounter"
@export var receivers_array: Array[String] = ["shaker_first_encounter"]
@export var shake_intensity: float = 0.2
@export var shake_duration: float = 0.2
@export var shake_needs_floor: bool = false
@export var one_shot: bool = false

var player: Player
var activated: bool = false


func _func_godot_apply_properties(properties: Dictionary) -> void:
	add_to_group(&"activatables", true)

	receivers = properties.get("receivers", "")
	receivers_array = []
	receivers_array.append_array(receivers.split(" ", false))

	one_shot = properties.get("one_shot", false)
	shake_intensity = properties.get("shake_intensity", 0.2)
	shake_duration = properties.get("shake_duration", 0.2)
	shake_needs_floor = properties.get("shake_needs_floor", false)


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	player = get_tree().get_first_node_in_group("player") as Player
	if not player:
		push_error("Player node not found in the scene tree.")
		return


func _activate(_activator: Activator = null) -> void:
	if activated:
		return

	activated = true
	_shake()

func _shake() -> void:
	if not player:
		player = get_tree().get_first_node_in_group("player") as Player
		if not player:
			push_error("Player node not found, cannot shake screen.")
			return

	player.shake_camera(shake_duration, shake_intensity, shake_needs_floor)
