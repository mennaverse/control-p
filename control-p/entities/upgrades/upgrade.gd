extends Area3D


@export var upgrade: Upgrade
@export var anim: AnimationPlayer

var pickup_upgrade_audio: AudioReference

func _ready() -> void:
	pickup_upgrade_audio = AudioReferences.get_audio(
		AudioPath.PLAYER,
		AudioPath.PICKUP,
		AudioPath.UPGRADE
	)

	if anim and not anim.has_animation(&"RESET") and anim.has_animation(&"idle"):
		anim.play(&"idle")

	for child in find_children("*", "MeshInstance3D"):
		if child is MeshInstance3D:
			child.layers = 1
	
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("pickup_upgrade"):
		body.pickup_upgrade(upgrade)
		AudioManager.play_audio(pickup_upgrade_audio)
		queue_free()
