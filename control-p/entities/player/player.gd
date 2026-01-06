extends CharacterBody3D


@export var player: PlayerComponent


func get_key(key: String) -> void:
	player.keys.append(key)


func get_thrown_up(force: float) -> void:
	if is_on_floor():
		velocity.y = force


func get_thrown(force_vec: Vector3) -> void:
	velocity = force_vec
