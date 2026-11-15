class_name DifficultyControl
extends MarginContainer


signal back_pressed()
signal difficulty_selected(difficulty: StringName)


const APPEAR_DURATION: float = 0.5
const FADE_DURATION: float = 0.1


@export var panels: Array[DifficultyPanel] = []
@export var back_button: Button


func _ready() -> void:
	for panel in panels:
		panel.selected.connect(_on_panel_selected)
		panel.modulate.a = 0.0

	offset_transform_position_ratio.y = 1.0

	back_button.pressed.connect(_on_back_button_pressed)

	hide()


func appear() -> void:
	show()

	var tween: Tween = create_tween()

	tween.tween_property(self, "offset_transform_position_ratio:y", 0.0, APPEAR_DURATION) \
		.set_ease(Tween.EASE_OUT) \
		.set_trans(Tween.TRANS_CIRC)

	tween.set_parallel(true)

	for i in panels.size():
		var panel: DifficultyPanel = panels[i]
		panel.modulate.a = 0.0
		tween.tween_property(panel, "modulate:a", 1.0, FADE_DURATION).set_delay(i * FADE_DURATION) \
			.set_ease(Tween.EASE_OUT) \
			.set_trans(Tween.TRANS_CIRC)


func disappear() -> void:
	var tween: Tween = create_tween()

	tween.tween_property(self, "offset_transform_position_ratio:y", 1.0, APPEAR_DURATION) \
		.set_ease(Tween.EASE_OUT) \
		.set_trans(Tween.TRANS_CIRC)

	tween.set_parallel(true)
	for i in panels.size():
		var panel: DifficultyPanel = panels[i]
		tween.tween_property(panel, "modulate:a", 0.0, FADE_DURATION).set_delay(i * FADE_DURATION) \
			.set_ease(Tween.EASE_OUT) \
			.set_trans(Tween.TRANS_CIRC)

	tween.tween_callback(hide).set_delay((panels.size() - 1) * FADE_DURATION)


func _on_back_button_pressed() -> void:
	back_pressed.emit()
	disappear()


func _on_panel_selected(difficulty: StringName) -> void:
	difficulty_selected.emit(difficulty)
	disappear()
