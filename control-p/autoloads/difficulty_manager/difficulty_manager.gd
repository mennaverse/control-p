extends Node


const DIFFICULTY_EASY = &"easy"
const DIFFICULTY_NORMAL = &"normal"
const DIFFICULTY_HARD = &"hard"
const DIFFICULTY_NIGHTMARE = &"nightmare"
const DIFFICULTIES = [DIFFICULTY_EASY, DIFFICULTY_NORMAL, DIFFICULTY_HARD, DIFFICULTY_NIGHTMARE]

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
				"fire_rate": 0.75,
				"enemy_health": 0.75,
				"enemy_bullet_speed": 0.75,
				"health_pickup_multiplier": 1.5
			}
		DIFFICULTY_NORMAL:
			return {
				"texture": "res://sprites/difficulties/normal.png",
				"name": tr("Normal"),
				"description": tr("A balanced challenge."),
				"fire_rate": 1.0,
				"enemy_health": 1.0,
				"enemy_bullet_speed": 1.0,
				"health_pickup_multiplier": 1.0
			}
		DIFFICULTY_HARD:
			return {
				"texture": "res://sprites/difficulties/hard.png",
				"name": tr("Hard"),
				"description": tr("For experienced players."),
				"fire_rate": 1.3,
				"enemy_health": 1.1,
				"enemy_bullet_speed": 1.3,
				"health_pickup_multiplier": 0.8
			}
		DIFFICULTY_NIGHTMARE:
			return {
				"texture": "res://sprites/difficulties/nightmare.png",
				"name": tr("Nightmare"),
				"description": tr("The worst one."),
				"fire_rate": 1.6,
				"enemy_health": 1.2,
				"enemy_bullet_speed": 1.6,
				"health_pickup_multiplier": 0.6
			}
		_:
			return {
				"name": tr("Unknown"),
				"description": tr("Unknown difficulty.")
			}
