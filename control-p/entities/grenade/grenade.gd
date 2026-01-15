class_name Grenade
extends RigidBody3D


@export var explosion_radius: float = 5.0
@export var explosion_force: float = 18.0
@export var damage: int = 32
@export var fuse_time: float = 2.0

@export var fuse_timer: Timer
@export var contact_area: Area3D


func _ready() -> void:
	fuse_timer.wait_time = fuse_time
	fuse_timer.one_shot = true
	fuse_timer.timeout.connect(explode)
	fuse_timer.start()


func explode() -> void:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var shape: SphereShape3D = SphereShape3D.new()
	shape.radius = explosion_radius
	
	var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis(), global_position)
	
	var results: Array[Dictionary] = space.intersect_shape(query)
	
	for hit in results:
		var body: CollisionObject3D = hit.collider
		if body is not Player and body.has_method("take_damage"):
			body.take_damage(damage)
		
		if body is RigidBody3D:
			var dir: Vector3 = (body.global_position - global_position).normalized()
			body.apply_impulse(dir * explosion_force)
		
		if body is CharacterBody3D:
			var dir: Vector3 = (body.global_position - global_position).normalized()
			body.velocity += dir * explosion_force
	
	queue_free()
