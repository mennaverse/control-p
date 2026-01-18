class_name UpgradeBullet
extends Area3D


@export var upgrade_name: PlayerManager.UpgradeNames
@export var bullet_type: Bullet.Types = Bullet.Types.FLAME


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("pickup_upgrade"):
		body.pickup_upgrade(self)
		queue_free()
