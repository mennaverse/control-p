@abstract
class_name Pickup
extends Resource


@export var model: PackedScene
@export var recoverable: bool = false
@export var recover_secs: float = 0.0


@abstract
func _can_pickup(player: Player) -> bool


@abstract
func _apply(player: Player) -> bool
