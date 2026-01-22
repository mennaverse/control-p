extends Area3D


@export var pickup: Pickup
@export var pulse: PulseComponent
@export var collision: CollisionShape3D
@export var recover_timer: Timer

var recovering: bool = false


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	body_entered.connect(_on_body_entered)
	recover_timer.timeout.connect(_on_recover)


func _on_body_entered(body: Node3D) -> void:
	if recovering:
		return
	
	if body is not Player:
		return
	
	if not pickup.can_pickup(body):
		return
	
	var consumed: bool = pickup.apply(body)
	if not consumed:
		return
	
	if pickup.recoverable and pickup.recover_secs > 0.0:
		_disable()
		recover_timer.start(pickup.recover_secs)
	else:
		queue_free()


func _disable() -> void:
	recovering = true
	collision.disabled = true
	pulse.start()


func _on_recover() -> void:
	recovering = false
	collision.disabled = false
	pulse.stop()
