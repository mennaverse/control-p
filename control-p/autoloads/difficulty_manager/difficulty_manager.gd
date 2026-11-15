extends Node


const DIFFICULTY_EASY = &"easy"
const DIFFICULTY_NORMAL = &"normal"
const DIFFICULTY_HARD = &"hard"
const DIFFICULTY_NIGHTMARE = &"nightmare"
const DIFFICULTIES = [DIFFICULTY_EASY, DIFFICULTY_NORMAL, DIFFICULTY_HARD, DIFFICULTY_NIGHTMARE]
const FIRE_RATE = "fire_rate"
const ENEMY_BULLET_SPEED = "enemy_bullet_speed"
const ENEMY_BULLET_DAMAGE = "enemy_bullet_damage"
const ENEMY_TOUCH_DAMAGE = "enemy_touch_damage"
const HEALTH_PICKUP_MULTIPLIER = "health_pickup_multiplier"

var current_difficulty: String = DIFFICULTY_NORMAL
var difficulty_info: Dictionary = {}


func set_difficulty(difficulty: String) -> void:
	if difficulty in DIFFICULTIES:
		current_difficulty = difficulty
		difficulty_info = get_difficulty_info(current_difficulty)


func get_difficulty_info(difficulty: String) -> Dictionary:
	match difficulty:
		DIFFICULTY_EASY:
			return {
				"texture": "res://sprites/difficulties/easy.png",
				"name": tr("Easy"),
				"description": tr("For a relaxed experience."),
				FIRE_RATE: 0.75,
				ENEMY_BULLET_SPEED: 0.8,
				ENEMY_BULLET_DAMAGE: 0.6,
				ENEMY_TOUCH_DAMAGE: 0.5,
				HEALTH_PICKUP_MULTIPLIER: 1.5
			}
		DIFFICULTY_NORMAL:
			return {
				"texture": "res://sprites/difficulties/normal.png",
				"name": tr("Normal"),
				"description": tr("A balanced challenge."),
				FIRE_RATE: 1.0,
				ENEMY_BULLET_SPEED: 1.0,
				ENEMY_BULLET_DAMAGE: 1.0,
				ENEMY_TOUCH_DAMAGE: 1.0,
				HEALTH_PICKUP_MULTIPLIER: 1.0
			}
		DIFFICULTY_HARD:
			return {
				"texture": "res://sprites/difficulties/hard.png",
				"name": tr("Hard"),
				"description": tr("For experienced players."),
				FIRE_RATE: 1.25,
				ENEMY_BULLET_SPEED: 1.2,
				ENEMY_BULLET_DAMAGE: 1.3,
				ENEMY_TOUCH_DAMAGE: 1.3,
				HEALTH_PICKUP_MULTIPLIER: 0.75
			}
		DIFFICULTY_NIGHTMARE:
			return {
				"texture": "res://sprites/difficulties/nightmare.png",
				"name": tr("Nightmare"),
				"description": tr("The worst one."),
				FIRE_RATE: 1.5,
				ENEMY_BULLET_SPEED: 1.4,
				ENEMY_BULLET_DAMAGE: 1.75,
				ENEMY_TOUCH_DAMAGE: 1.5,
				HEALTH_PICKUP_MULTIPLIER: 0.5
			}
		_:
			return {
				"name": tr("Unknown"),
				"description": tr("Unknown difficulty.")
			}


func multiply(key: String, value: float = 1.0) -> float:
	return value * difficulty_info.get(key, 1.0)
