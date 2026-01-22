@abstract
class_name Upgrade
extends Resource


@export_category("Identification")
@export var name: StringName

@export_category("Gameplay")
@export var description: String
@export var icon: Texture2D


@abstract
func _apply(player: Player) -> void

@abstract
func _remove(player: Player) -> void

@abstract
func _animation(player: Player) -> void
