extends Node


@export var death_screen: Control
@export var anim: AnimationPlayer


func _ready() -> void:
	death_screen.visible = false


func open() -> void:
	death_screen.visible = true
	anim.play_backwards("close")


func close() -> void:
	death_screen.visible = true
	anim.play("close")


func hide() -> void:
	death_screen.visible = false
