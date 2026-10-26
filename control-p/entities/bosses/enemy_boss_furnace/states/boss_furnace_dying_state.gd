class_name BossFurnaceDyingState
extends BossStateNode


var explosion_finished: bool = false
var animation_finished: bool = false
var upgrade_spawned: bool = false
var obj: EnemyBossFurnace


func _post_setup() -> void:
	obj = boss.object as EnemyBossFurnace


func _enter_state() -> void:
	explosion_finished = false
	animation_finished = false
	upgrade_spawned = false

	obj.disable_collisions()

	if not obj.explosion_player.spawned_upgrade.is_connected(_on_explosion_spawned_upgrade):
		obj.explosion_player.spawned_upgrade.connect(_on_explosion_spawned_upgrade)
	if not obj.explosion_player.explosion_finished.is_connected(_on_explosion_finished):
		obj.explosion_player.explosion_finished.connect(_on_explosion_finished)
	if not obj.animation_player.animation_finished.is_connected(_on_animation_finished):
		obj.animation_player.animation_finished.connect(_on_animation_finished)
	if obj.animation_player.has_animation(&"exploding"):
		obj.animation_player.play(&"exploding")
		obj.explosion_player.play_explosion(boss.player)
	else:
		boss.change_state(&"dead")


func _exit_state() -> void:
	if obj.animation_player.animation_finished.is_connected(_on_animation_finished):
		obj.animation_player.animation_finished.disconnect(_on_animation_finished)
	if obj.explosion_player.explosion_finished.is_connected(_on_explosion_finished):
		obj.explosion_player.explosion_finished.disconnect(_on_explosion_finished)
	if obj.explosion_player.spawned_upgrade.is_connected(_on_explosion_spawned_upgrade):
		obj.explosion_player.spawned_upgrade.disconnect(_on_explosion_spawned_upgrade)


func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"exploding":
		animation_finished = true
		if explosion_finished and upgrade_spawned:
			boss.change_state(&"dead")


func _on_explosion_finished() -> void:
	explosion_finished = true
	if animation_finished and upgrade_spawned:
		boss.change_state(&"dead")


func _on_explosion_spawned_upgrade(spawn_position: Vector3) -> void:
	boss.spawn_upgrade(spawn_position)
	upgrade_spawned = true
	boss.enabled = false
