class_name UpgradeBody
extends Area3D


enum BodyUpgrades {
	DOUBLE_JUMP,
	PARRY,
	GRENADE_LAUNCHER
}


@export var upgrade_name: PlayerManager.UpgradeNames
@export var body_upgrade: BodyUpgrades = BodyUpgrades.DOUBLE_JUMP

var anim: AnimationPlayer


func _ready() -> void:
	anim = find_child("AnimationPlayer")
	if anim and anim.has_animation(&"idle"):
		anim.play(&"idle")
	
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("pickup_upgrade"):
		body.pickup_upgrade(self)
		queue_free()
