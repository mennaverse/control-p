class_name PauseContainer
extends Control


const TWEEN_DURATION: float = 0.3
const QUIT_MENU_TEXT: String = "Quit to main menu"
const QUIT_DESKTOP_TEXT: String = "Quit to desktop"
const CONFIRMATION_TEXT: String = "Are you sure?"

@export_file("*.tscn") var main_menu_scene_path: String
@export var resume_button: Button
@export var collectables_button: Button
@export var settings_button: Button
@export var quit_menu_button: Button
@export var quit_desktop_button: Button

var confirmation_exit_menu: bool = false
var confirmation_exit_desktop: bool = false

var _settings_menu_on: bool = false


func _ready() -> void:
	resume_button.pressed.connect(_on_resume_button_pressed)
	collectables_button.pressed.connect(_on_collectables_button_pressed)
	settings_button.pressed.connect(_on_settings_button_pressed)
	quit_menu_button.pressed.connect(_on_quit_menu_button_pressed)
	quit_desktop_button.pressed.connect(_on_quit_desktop_button_pressed)


func appear() -> void:
	visible = true
	_settings_menu_on = false
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	mouse_filter = Control.MOUSE_FILTER_STOP
	_post_appear.call_deferred()


func disappear() -> void:
	if _settings_menu_on and SettingsPanel.main_panel.visible:
		_settings_menu_on = false
		SettingsPanel.disappear()
		return

	confirmation_exit_menu = false
	quit_menu_button.text = tr(QUIT_MENU_TEXT)
	confirmation_exit_desktop = false
	quit_desktop_button.text = tr(QUIT_DESKTOP_TEXT)
	_settings_menu_on = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func _post_appear() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "offset_transform_scale:y", 1.0, TWEEN_DURATION).from(0.0)


func _on_resume_button_pressed() -> void:
	disappear()


func _on_collectables_button_pressed() -> void:
	pass


func _on_settings_button_pressed() -> void:
	_settings_menu_on = true
	SettingsPanel.appear()


func _on_quit_menu_button_pressed() -> void:
	if not confirmation_exit_menu:
		confirmation_exit_menu = true
		quit_menu_button.text = tr(CONFIRMATION_TEXT)

		confirmation_exit_desktop = false
		quit_desktop_button.text = tr(QUIT_DESKTOP_TEXT)
	else:
		PlayerManager.reset_run()
		confirmation_exit_menu = false
		quit_menu_button.text = tr(QUIT_MENU_TEXT)
		get_tree().paused = false
		LevelManager.change_level(main_menu_scene_path, false)


func _on_quit_desktop_button_pressed() -> void:
	if not confirmation_exit_desktop:
		confirmation_exit_desktop = true
		quit_desktop_button.text = tr(CONFIRMATION_TEXT)

		confirmation_exit_menu = false
		quit_menu_button.text = tr(QUIT_MENU_TEXT)
	else:
		PlayerManager.reset_run()
		# TODO: Save the game before quitting to desktop
		# SaveManager.save_game(Consts.AUTOSAVE_SLOT, LevelManager.scene_id)
		confirmation_exit_desktop = false
		quit_desktop_button.text = tr(QUIT_DESKTOP_TEXT)
		get_tree().quit()
