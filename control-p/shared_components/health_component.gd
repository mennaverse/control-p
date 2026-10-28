class_name HealthComponent
extends Node


signal health_changed(current_life: float)
signal took_damage(amount: float)
signal died


@export var infinite_life: bool = false
@export var max_health: float = 125.0
@export var initial_health: float = 125.0

var damage_cooldown: float = 0.7
var taking_damage: bool = false
var taking_damage_cooldown: float = 0.0
var taking_damage_amount: float = 7.0
var alive: bool = true

@onready var current_health: float = initial_health:
	set(value):
		current_health = value
		health_changed.emit(value)


func _ready() -> void:
	set_process(false)


func _process(delta: float) -> void:
	if not taking_damage:
		return
	
	taking_damage_cooldown += delta
	if taking_damage_cooldown >= damage_cooldown:
		take_damage(taking_damage_amount)
		taking_damage_cooldown = 0.0


func heal(amount: float, overheal: bool = false) -> void:
	var new_amount: float = amount
	var multiplier: float = DifficultyManager.difficulty_info.get(
			DifficultyManager.HEALTH_PICKUP_MULTIPLIER,
			1.0
	)
	amount = new_amount * multiplier

	if overheal:
		current_health += amount
		return
	
	current_health = minf(current_health + amount, max_health)


func start_take_damage_slowly(amount: float, every_x_seconds: float) -> void:
	taking_damage = true
	take_damage(amount)
	damage_cooldown = every_x_seconds
	taking_damage_amount = amount
	taking_damage_cooldown = 0.0
	set_process(true)


func stop_take_damage_slowly() -> void:
	taking_damage = false
	taking_damage_amount = 0
	taking_damage_cooldown = 0.0
	set_process(false)


func take_damage(amount: float) -> void:
	if infinite_life or not alive:
		return
	
	current_health = maxf(current_health - amount, 0.0)
	took_damage.emit(amount)

	if current_health <= 0.0:
		die()


func die() -> void:
	alive = false
	died.emit()
