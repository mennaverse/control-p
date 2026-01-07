class_name UpgradeBullet
extends Area3D


@export var bullet_type: GameEnums.BulletTypes = GameEnums.BulletTypes.FLAME
@export var rotate_speed: float = 100.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if visible:
		rotate_y(-deg_to_rad(rotate_speed) * delta)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("pickup_upgrade"):
		body.pickup_upgrade(self)
		queue_free()
