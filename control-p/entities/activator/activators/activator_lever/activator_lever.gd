@tool
class_name ActivatorLever
extends Area3D


const ACTIVATION_ANIMATION: StringName = &"activation"
const IDLE_ANIMATION: StringName = &"idle"


@export var emitters: String
@export var params: String
@export var one_shot: bool = true
@export var activator: Activator
@export var anim: AnimationPlayer


func _func_godot_build_complete() -> void:
	activator = Activator.spawn(self)


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	if not activator:
		activator = get_node_or_null("Activator") as Activator

	activator.activated.connect(_on_activator_activated)
	activator.state_restored.connect(_on_activator_state_restored)

	_show_current_state()


func can_use(_player: Player = null) -> bool:
	if not activator:
		return false

	return activator.can_use()


func use(player: Player = null) -> void:
	activator.use(player)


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
	if anim and anim.has_animation(ACTIVATION_ANIMATION):
		anim.play(ACTIVATION_ANIMATION)


func _on_activator_state_restored() -> void:
	_show_current_state()
