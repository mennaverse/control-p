class_name Grenade
extends RigidBody3D


@export var explosion_radius: float = 5.0
@export var explosion_force: float = 12.0
@export var damage: int = 32
@export var fuse_time: float = 2.0

@export var explosion_scene: PackedScene
@export var fuse_timer: Timer
@export var contact_area: Area3D
@export var collision: CollisionShape3D

var bullets_node: Node3D


func _ready() -> void:
	add_to_group("not_explodable")
	contact_area.add_to_group("not_explodable")
	
	var player: Player = get_tree().get_first_node_in_group("player")
	add_collision_exception_with(player)
	
	contact_area.body_entered.connect(_on_body_entered)
	contact_area.area_entered.connect(_on_area_entered)


func explode() -> void:
	var audio: AudioReference = AudioReferences.get_audio(
			AudioReference.PLAYER,
			AudioReference.GRENADE_LAUNCHER,
			AudioReference.EXPLOSION
	)
	
	AudioManager.play_audio(audio, global_position)
	
	var explosion: Explosion = explosion_scene.instantiate()
	explosion.top_level = true
	bullets_node.add_child(explosion)
	explosion.global_position = global_position
	
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var shape: SphereShape3D = SphereShape3D.new()
	shape.radius = explosion_radius
	
	var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis(), global_position)
	
	var results: Array[Dictionary] = space.intersect_shape(query)
	
	for hit in results:
		var body: CollisionObject3D = hit.collider
		
		if body is not Grenade and body.has_method("explode"):
			body.explode(damage)
		
		if body is RigidBody3D:
			var dir: Vector3 = (body.global_position - global_position).normalized()
			body.apply_impulse(dir * explosion_force)
		
		if body is CharacterBody3D:
			var dir: Vector3 = (body.global_position - global_position).normalized()
			body.velocity += dir * explosion_force
	
	queue_free()


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		return
	
	if not body.is_in_group("not_explodable"):
		explode()


func _on_area_entered(area: Area3D) -> void:
	if not area.is_in_group("not_explodable"):
		explode()
