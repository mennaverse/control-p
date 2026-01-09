class_name BoatCarryArea
extends Area3D


@export var path_id: String = "boat_01"

var carried_bodies: Array[CharacterBody3D] = []
var boat_controller: BoatController
var position_offset: Vector3


func _ready() -> void:
	for node in get_tree().get_nodes_in_group("activatables"):
		if node is BoatController:
			if node.path_id == path_id:
				boat_controller = node
				break
	
	if boat_controller:
		position_offset = boat_controller.global_position - global_position
		boat_controller.carry_area = self
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(_delta: float) -> void:
	if boat_controller and boat_controller.is_moving:
		global_position = boat_controller.global_position - position_offset


func move_bodies(delta_move: Vector3) -> void:
	for body in carried_bodies:
		if body is CharacterBody3D:
			if not body.is_on_floor():
				return
		body.global_position += delta_move


func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		carried_bodies.append(body)


func _on_body_exited(body: Node3D) -> void:
	if body is CharacterBody3D:
		carried_bodies.erase(body)
