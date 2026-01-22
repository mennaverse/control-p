class_name ParryUpgrade
extends Upgrade


func _apply(player: Player) -> void:
	player.can_parry = true


func _remove(player: Player) -> void:
	player.can_parry = false


func _animation(player: Player) -> void:
	if player.parry.anim.has_animation(&"picked_up"):
		player.gun.shooting_arm.hide_arm()
		player.parry.parry_arm.show()
		player.parry.anim.play(&"picked_up")
		player.parry.anim.animation_finished.connect(_on_animation_finished.bind(player))


func _on_animation_finished(_anim_name: StringName, player: Player) -> void:
	player.gun.shooting_arm.show_arm()
	player.parry.parry_arm.hide()
	player.parry.anim.animation_finished.disconnect(_on_animation_finished)
	
