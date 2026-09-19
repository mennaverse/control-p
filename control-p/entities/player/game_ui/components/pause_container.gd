class_name PauseContainer
extends Control


@export var resume_button: Button
@export var collectables_button: Button
@export var settings_button: Button
@export var quit_menu_button: Button
@export var quit_desktop_button: Button

var confirmation_exit_menu: bool = false
var confirmation_exit_desktop: bool = false


func _ready() -> void:
	resume_button.pressed.connect(_on_resume_button_pressed)
	collectables_button.pressed.connect(_on_collectables_button_pressed)
	settings_button.pressed.connect(_on_settings_button_pressed)
	quit_menu_button.pressed.connect(_on_quit_menu_button_pressed)
	quit_desktop_button.pressed.connect(_on_quit_desktop_button_pressed)


func appear() -> void:
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	mouse_filter = Control.MOUSE_FILTER_STOP
	_post_appear.call_deferred()


func disappear() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _post_appear() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "offset_transform_scale:y", 1.0, 0.3).from(0.0)


func _on_resume_button_pressed() -> void:
	disappear()


func _on_collectables_button_pressed() -> void:
	pass


func _on_settings_button_pressed() -> void:
	SettingsPanel.appear()


func _on_quit_menu_button_pressed() -> void:
	if not confirmation_exit_menu:
		confirmation_exit_menu = true
		quit_menu_button.text = "Are you sure?"
	else:
		confirmation_exit_menu = false
		quit_menu_button.text = "Quit to main menu"


func _on_quit_desktop_button_pressed() -> void:
	if not confirmation_exit_desktop:
		confirmation_exit_desktop = true
		quit_desktop_button.text = "Are you sure?"
	else:
		confirmation_exit_desktop = false
		quit_desktop_button.text = "Quit to desktop"
		get_tree().quit()
