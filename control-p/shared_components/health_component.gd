class_name HealthComponent
extends Node


signal health_changed(current_life: int)
signal died


@export var infinite_life: bool = false
@export var max_health: int = 125
@export var initial_health: int = 125

var damage_cooldown: float = 0.7
var taking_damage: bool = false
var taking_damage_cooldown: float = 0.0
var taking_damage_amount: int = 7
var alive: bool = true

@onready var current_health: int = initial_health


func _process(delta: float) -> void:
	if not taking_damage:
		return
	
	taking_damage_cooldown += delta
	if taking_damage_cooldown >= damage_cooldown:
		take_damage(taking_damage_amount)
		taking_damage_cooldown = 0.0


func heal(amount: int) -> void:
	current_health = mini(current_health + amount, max_health)
	health_changed.emit(current_health)


func start_take_damage_slowly(amount: int, every_x_seconds: float) -> void:
	taking_damage = true
	take_damage(amount)
	damage_cooldown = every_x_seconds
	taking_damage_amount = amount
	taking_damage_cooldown = 0.0


func stop_take_damage_slowly() -> void:
	taking_damage = false
	taking_damage_amount = 0
	taking_damage_cooldown = 0.0


func take_damage(amount: int) -> void:
	if infinite_life or not alive:
		return
	
	current_health = maxi(current_health - amount, 0)
	health_changed.emit(current_health)
	
	if current_health <= 0:
		die()


func shot(bullet: Bullet) -> void:
	take_damage(bullet.damage)


func enemy_shot(enemy_bullet: EnemyBullet) -> void:
	take_damage(enemy_bullet.damage)


func die() -> void:
	alive = false
	died.emit()
