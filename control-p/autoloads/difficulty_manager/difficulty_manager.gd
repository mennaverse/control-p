extends Node


const DIFFICULTY_EASY = &"easy"
const DIFFICULTY_NORMAL = &"normal"
const DIFFICULTY_HARD = &"hard"
const DIFFICULTY_NIGHTMARE = &"nightmare"
const DIFFICULTIES = [DIFFICULTY_EASY, DIFFICULTY_NORMAL, DIFFICULTY_HARD, DIFFICULTY_NIGHTMARE]
const FIRE_RATE = "fire_rate"
const ENEMY_HEALTH = "enemy_health"
const ENEMY_BULLET_SPEED = "enemy_bullet_speed"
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
				ENEMY_HEALTH: 0.75,
				ENEMY_BULLET_SPEED: 0.75,
				HEALTH_PICKUP_MULTIPLIER: 1.5
			}
		DIFFICULTY_NORMAL:
			return {
				"texture": "res://sprites/difficulties/normal.png",
				"name": tr("Normal"),
				"description": tr("A balanced challenge."),
				FIRE_RATE: 1.0,
				ENEMY_HEALTH: 1.0,
				ENEMY_BULLET_SPEED: 1.0,
				HEALTH_PICKUP_MULTIPLIER: 1.0
			}
		DIFFICULTY_HARD:
			return {
				"texture": "res://sprites/difficulties/hard.png",
				"name": tr("Hard"),
				"description": tr("For experienced players."),
				FIRE_RATE: 1.3,
				ENEMY_HEALTH: 1.1,
				ENEMY_BULLET_SPEED: 1.3,
				HEALTH_PICKUP_MULTIPLIER: 0.8
			}
		DIFFICULTY_NIGHTMARE:
			return {
				"texture": "res://sprites/difficulties/nightmare.png",
				"name": tr("Nightmare"),
				"description": tr("The worst one."),
				FIRE_RATE: 1.6,
				ENEMY_HEALTH: 1.2,
				ENEMY_BULLET_SPEED: 1.6,
				HEALTH_PICKUP_MULTIPLIER: 0.6
			}
		_:
			return {
				"name": tr("Unknown"),
				"description": tr("Unknown difficulty.")
			}
