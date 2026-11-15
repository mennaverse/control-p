@tool
class_name PickupBase
extends Area3D


@export var model: Node3D
@export var pickup: Pickup
@export var pulse: PulseComponent
@export var transparency: TransparencyComponent
@export var collision: CollisionShape3D
@export var recover_timer: Timer
@export var diffs: Array[String] = []

var recovering: bool = false


func _func_godot_apply_properties(properties: Dictionary) -> void:
	diffs.clear()
	for diff: String in properties.get("diff", "easy normal hard nightmare").split(" "):
		diffs.append(diff)


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	if not diffs.is_empty():
		if DifficultyManager.current_difficulty not in diffs:
			queue_free()
			return
	
	pickup._on_spawn(self)
	body_entered.connect(_on_body_entered)
	if recover_timer:
		recover_timer.timeout.connect(_on_recover)
	
	PlayerManager.upgraded.connect(_on_upgraded)


func _on_body_entered(body: Node3D) -> void:
	if recovering or body is not Player:
		return
	
	if not pickup._can_pickup(body):
		return
	
	var consumed: bool = pickup._apply(body)
	if not consumed:
		return

	var audio: AudioReference = pickup._get_sound()
	if audio:
		AudioManager.play_audio(audio)
	
	if pickup.recoverable and pickup.recover_secs > 0.0:
		recovering = true
		pickup._on_disable(self)
		recover_timer.start(pickup.recover_secs)
	else:
		set_picked_up()
		queue_free()


func _on_recover() -> void:
	recovering = false
	pickup._on_recover(self)


func _on_upgraded(upgrade: Upgrade) -> void:
	pickup._on_upgraded(self, upgrade)


func has_already_been_picked_up() -> bool:
	if pickup.recoverable:
		return false

	if PlayerManager.has_entity_state(name):
		var state: Dictionary = PlayerManager.get_entity_state(name)
		if state.has("picked_up"):
			return state.get("picked_up", false)

	return false


func set_picked_up(picked_up: bool = true) -> void:
	PlayerManager.set_entity_state(name, {
		"picked_up": picked_up
	})
