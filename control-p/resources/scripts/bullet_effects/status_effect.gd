class_name StatusEffect
extends Resource


enum StackMode {
	REFRESH_DURATION,
	STACK_INTENSITY,
	STACK_COUNT,
	IGNORE,
}


@export var name: StringName = &"normal"
@export var display_name: StringName = &"normal"
@export var duration: float = 1.0
@export var tick_rate: float = 0.2
@export var max_stacks: int = 1
@export var stack_mode: StackMode = StackMode.REFRESH_DURATION
@export var icon: Texture2D
@export var logic: StatusEffectLogic
