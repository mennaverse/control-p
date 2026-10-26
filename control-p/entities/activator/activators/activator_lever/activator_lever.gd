@tool
class_name ActivatorLever
extends Area3D


const ACTIVATED_STATE_KEY: String = "activated"
const ACTIVATION_ANIMATION: StringName = &"activation"
const IDLE_ANIMATION: StringName = &"idle"


@export var emitters: String
@export var params: String
@export var one_shot: bool = true
@export var activator: Activator
@export var anim: AnimationPlayer

var lever_audio: AudioReference


func _func_godot_build_complete() -> void:
	activator = Activator.spawn(self)


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	lever_audio = AudioReferences.get_audio(
			AudioPath.ENVIRONMENT,
			AudioPath.LEVER
	)

	if not activator:
		activator = get_node_or_null("Activator") as Activator

	if activator:
		if PlayerManager.has_entity_state(name):
			activator.already_activated = PlayerManager.get_entity_state(name).get(ACTIVATED_STATE_KEY, activator.already_activated).get(ACTIVATED_STATE_KEY, activator.already_activated)
		activator.activated.connect(_on_activator_activated)
		activator.state_restored.connect(_on_activator_state_restored)

	_show_current_state()


func can_use(_player: Player = null) -> bool:
	if not activator:
		return false

	return activator.can_use()


func use(player: Player = null) -> void:
	if activator.use(player):
		AudioManager.play_audio_3d(lever_audio, global_position)


func _show_current_state() -> void:
	if activator.already_activated:
		_show_activated_pose()
	else:
		_show_idle_pose()


func _show_idle_pose() -> void:
	if anim and anim.has_animation(IDLE_ANIMATION):
		anim.play(IDLE_ANIMATION)


func _show_activated_pose() -> void:
	if not anim or not anim.has_animation(ACTIVATION_ANIMATION):
		return

	anim.play(ACTIVATION_ANIMATION)
	anim.seek(anim.get_animation(ACTIVATION_ANIMATION).length, true)
	anim.pause()


func _on_activator_activated() -> void:
	PlayerManager.set_entity_state(name, {
		ACTIVATED_STATE_KEY: true
	})

	if anim and anim.has_animation(ACTIVATION_ANIMATION):
		anim.play(ACTIVATION_ANIMATION)


func _on_activator_state_restored() -> void:
	if activator:
		if PlayerManager.has_entity_state(name):
			activator.already_activated = PlayerManager.get_entity_state(name) \
				.get(ACTIVATED_STATE_KEY, activator.already_activated)
	_show_current_state()
