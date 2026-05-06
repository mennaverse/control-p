class_name ExplosionPlayer
extends Node3D


signal spawned_upgrade(spawn_position: Vector3)
signal explosion_finished()


@export var animation_player: AnimationPlayer


func _ready() -> void:
	animation_player.animation_finished.connect(_on_animation_finished)


func play_explosion() -> void:
	if animation_player.has_animation(&"explosion"):
		animation_player.play(&"explosion")


func spawn_upgrade() -> void:
	var parent: Node = get_parent()
	if not parent:
		push_warning("Cannot spawn upgrade without a parent node.")
		return

	if parent is Node3D:
		spawned_upgrade.emit(parent.global_position)


func _on_animation_finished(_anim_name: StringName) -> void:
	if _anim_name == &"explosion":
		explosion_finished.emit()
