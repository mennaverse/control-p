@tool
extends Area3D


@export var bullet_type: BulletType
@export var pulse: PulseComponent
@export var recover_timer: Timer
@export var collision: CollisionShape3D
@export var bullet_amount: int = 25
@export var recoverable: bool = true
@export var recover_secs: float = 5.0


func _ready() -> void:
	if Engine.is_editor_hint():
		for child in find_children("*", "MeshInstance3D"):
			if child is MeshInstance3D:
				child.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		return
	
	body_entered.connect(_on_body_entered)
	recover_timer.timeout.connect(_on_recover_timeout)
	
	PlayerManager.upgraded_bullet.connect(_on_player_upgraded_bullet)
	
	_set_transparency_from_player()


func recover() -> void:
	_set_transparency(false)


func _set_transparency_from_player() -> void:
	var has_bullet_type: bool = BulletManager.has_bullet_type(bullet_type)
	
	collision.disabled = not has_bullet_type
	pulse.set_material_transparent(not has_bullet_type)


func _set_transparency(transparent: bool) -> void:
	collision.disabled = transparent
	
	if transparent:
		pulse.start()
	else:
		pulse.stop()


func _on_player_upgraded_bullet(type: BulletType) -> void:
	if type != bullet_type:
		return
	
	_set_transparency_from_player()


func _on_body_entered(body: Node3D) -> void:
	if body.has_method("pickup_ammo"):
		var collected: bool = body.pickup_ammo(bullet_type, bullet_amount)
		if not collected:
			return
		
		if recoverable and recover_secs > 0.0:
			_set_transparency(true)
			recover_timer.start(recover_secs)
			return
		
		queue_free()


func _on_recover_timeout() -> void:
	recover()
