class_name StatusEffectType
extends Resource


enum StackMode {
	REFRESH_DURATION,
	STACK_INTENSITY,
	STACK_COUNT,
	IGNORE,
}


@export var name: String
@export var display_name: String
@export var icon: Texture2D
@export var stack_mode: StackMode = StackMode.REFRESH_DURATION
@export var logic: StatusEffectLogic
