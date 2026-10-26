@tool
class_name TeleporterAB
extends Area3D


enum TeleporterColor {
	BLUE,
	GREEN,
	RED,
}


@export var one_way: bool = true
@export var active: bool = true
@export var activatable: bool = false
@export var receivers: String = "teleporter_01"
@export var receivers_array: Array[String] = ["teleporter_01"]
@export var teleporter_name: String = "teleporter_01"
@export var selected_model: TeleporterColor = TeleporterColor.BLUE
@export var models: Dictionary[TeleporterColor, Node3D]
@export var collision: CollisionShape3D

var model: Node3D
var anim: AnimationPlayer
var target_teleporter: TeleporterAB


func _ready() -> void:
	if Engine.is_editor_hint():
		if activatable:
			add_to_group("activatables", true)
		return
	
	for node: Node3D in models.values():
		node.hide()
	
	model = models[selected_model]
	model.show()
	
	anim = model.get_node_or_null("AnimationPlayer")
	if anim:
		anim.play(&"idle")
	
	if active:
		enable()
	else:
		disable()
	
	find_matching_teleporter.call_deferred()


func find_matching_teleporter() -> void:
	for teleporter in get_tree().get_nodes_in_group("teleports"):
		if teleporter is TeleporterAB:
			if teleporter.teleporter_name == teleporter_name and teleporter.name != name:
				target_teleporter = teleporter
				break
	
	if target_teleporter:
		body_entered.connect(_on_body_entered)
	
	if not one_way:
		body_exited.connect(_on_body_exited)


func enable() -> void:
	if anim and not anim.is_playing():
		anim.play()
	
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
	if "can_teleport" in body and body.can_teleport:
		if one_way:
			target_teleporter.disable()
			disable()
		
		if body is CharacterBody3D:
			var delta: float = body.global_rotation.y - target_teleporter.global_rotation.y
			
			body.velocity = body.velocity.rotated(
					Vector3.UP,
					-delta
			)

		if body is Player:
			body.animate_teleport()
		
		body.global_position = target_teleporter.global_position
		body.global_rotation = target_teleporter.global_rotation


func _on_body_exited(body: Node3D) -> void:
	if "can_teleport" in body and body.can_teleport:
		if not one_way:
			target_teleporter.enable()
			enable()
