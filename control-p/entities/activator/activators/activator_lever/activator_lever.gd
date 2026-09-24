class_name ActivatorLever
extends Area3D


@export var target_names: String
@export var params: String
@export var one_shot: bool = true
@export var activator: Activator
@export var anim: AnimationPlayer


func _ready() -> void:
	if anim and anim.has_animation("idle"):
		anim.play("idle")

	activator = Activator.spawn(self)
	_check_already_activated.call_deferred()


func _check_already_activated() -> void:
	print("Checking already activated targets...")
	for target in activator.targets:
		if (
			"target_name" in target
			and not target.target_name.is_empty()
			and PlayerManager.checkpoint
			and PlayerManager.checkpoint.triggered_events.has(target.target_name)
		):
			print("Already activated: ", target.target_name)
			use()
			return


func use(player: Player = null) -> void:
	if not activator.use(player):
		return

	if anim and anim.has_animation("activation"):
		anim.play("activation")
