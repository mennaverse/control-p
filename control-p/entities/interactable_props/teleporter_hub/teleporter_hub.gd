@tool
class_name TeleporterHub
extends Area3D


@export var active: bool = true
@export var activatable: bool = false
@export var receivers: String = "teleporter_level"
@export var receivers_array: Array[String] = ["teleporter_level"]
@export var target_level: String = "level_hub"
@export var collision: CollisionShape3D
@export var model: Node3D

var anim: AnimationPlayer


func _ready() -> void:
	if Engine.is_editor_hint():
		if activatable:
			add_to_group("activatables", true)
		return
	
	for child in model.find_children("*", "MeshInstance3D"):
		if child is MeshInstance3D:
			child.transparency = 0.65
	
	body_entered.connect(_on_body_entered)

	anim = model.get_node_or_null("AnimationPlayer")
	if anim:
		anim.play(&"idle")


func enable() -> void:
	if anim:
		anim.play(&"idle")
	
	for child in model.find_children("*", "MeshInstance3D"):
		if child is MeshInstance3D:
			child.transparency = 0.65
	
	collision.disabled = false


func disable() -> void:
	if anim:
		anim.pause()
	
	for child in model.find_children("*", "MeshInstance3D"):
		if child is MeshInstance3D:
			child.transparency = 0.85
	
	collision.disabled = true


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		PlayerManager.can_move = false
		PlayerManager.checkpoint = null
		SaveManager.save_game(Consts.AUTOSAVE_SLOT, target_level)
		LevelManager.change_level(target_level)
