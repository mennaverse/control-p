extends Area3D


@export var upgrade: Upgrade

var anim: AnimationPlayer


func _ready() -> void:
	anim = find_child("AnimationPlayer")
	if anim and not anim.has_animation(&"RESET") and anim.has_animation(&"idle"):
		anim.play(&"idle")
	
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("pickup_upgrade"):
		body.pickup_upgrade(upgrade)
		queue_free()
