class_name PickupBase
extends Area3D


@export var model: Node3D
@export var pickup: Pickup
@export var pulse: PulseComponent
@export var transparency: TransparencyComponent
@export var collision: CollisionShape3D
@export var recover_timer: Timer

var recovering: bool = false


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	pickup._on_spawn(self)
	body_entered.connect(_on_body_entered)
	if recover_timer:
		recover_timer.timeout.connect(_on_recover)
	
	PlayerManager.upgraded.connect(_on_upgraded)


func _on_body_entered(body: Node3D) -> void:
	if recovering or body is not Player:
		return
	
	if not pickup._can_pickup(body):
		return
	
	var consumed: bool = pickup._apply(body)
	if not consumed:
		return
	
	if pickup.recoverable and pickup.recover_secs > 0.0:
		recovering = true
		pickup._on_disable(self)
		recover_timer.start(pickup.recover_secs)
	else:
		queue_free()


func _on_recover() -> void:
	recovering = false
	pickup._on_recover(self)


func _on_upgraded(upgrade: Upgrade) -> void:
	pickup._on_upgraded(self, upgrade)
