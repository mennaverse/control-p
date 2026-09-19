extends Node


signal restarted(from_checkpoint: bool)


const NO_TIMER_VALUE: float = 0.0

@export var restart_threshold: float = 1.0
@export var death_screen: Control
@export var anim: AnimationPlayer
@export var elements: Control
@export var label_title: RichTextLabel
@export var printer_image_anim: AnimationPlayer
@export var restart_progress_bar: TextureProgressBar

var restart_timer: float = 0.0

var _already_restarted: bool = false
var _restart_checkpoint: bool = false
var _alive: bool = true
var pressed_restart_early: bool = false
var _close_played: bool = false


func _ready() -> void:
	restarted.connect(_on_restarted)
	_update_restart_progress_bar(NO_TIMER_VALUE)
	PlayerManager.alive_changed.connect(_on_alive_changed)
	death_screen.visible = false

	printer_image_anim.play("print")
	elements.visible = false


func _process(delta: float) -> void:
	if LevelManager.is_loading_scene:
		return

	if Input.is_action_just_released("restart_checkpoint") or Input.is_action_just_released("restart_map"):
		_already_restarted = false
		restart_timer = NO_TIMER_VALUE
		_update_restart_progress_bar(restart_timer)
		return

	if _already_restarted:
		return

	if Input.is_action_pressed("restart_checkpoint"):
		_restart_checkpoint = true
		if _alive:
			restart_timer += delta
			_update_restart_progress_bar(restart_timer)
		else:
			pressed_restart_early = true
			_trigger_restart()
	elif Input.is_action_pressed("restart_map"):
		_restart_checkpoint = false
		restart_timer += delta
		_update_restart_progress_bar(restart_timer)
	else:
		restart_timer = NO_TIMER_VALUE
		_update_restart_progress_bar(restart_timer)

	if restart_timer >= restart_threshold:
		_trigger_restart()


func _trigger_restart() -> void:
	if _already_restarted:
		return

	_already_restarted = true
	restart_timer = NO_TIMER_VALUE
	_update_restart_progress_bar(NO_TIMER_VALUE)

	PlayerManager.should_spawn_at_checkpoint = _restart_checkpoint
	get_tree().paused = false

	LevelManager.reload_level(_alive or not _close_played)
	restarted.emit(_restart_checkpoint)


func open() -> void:
	death_screen.visible = true
	anim.play_backwards("close")

	pressed_restart_early = false
	_close_played = false

	var has_to_hide_elements: bool = not _alive
	if has_to_hide_elements:
		elements.visible = not has_to_hide_elements
		elements.modulate.a = 1.0
		var tween: Tween = create_tween()
		tween.tween_property(elements, "modulate:a", 0.0, 0.5).from(1.0)


func close(show_elements: bool = false) -> void:
	death_screen.visible = true
	elements.visible = show_elements
	_close_played = true

	anim.play("close")

	if show_elements:
		elements.modulate.a = 0.0
		var tween: Tween = create_tween()
		tween.tween_property(elements, "modulate:a", 1.0, 0.5).from(0.0).set_delay(0.6)

	await anim.animation_finished


func hide() -> void:
	death_screen.visible = false
	elements.visible = false


func _on_alive_changed(alive: bool) -> void:
	_alive = alive
	if alive:
		pressed_restart_early = false


func _on_restarted(_from_checkpoint: bool) -> void:
	Input.action_release("restart_checkpoint")
	Input.action_release("restart_map")
	_already_restarted = false
	_restart_checkpoint = false


func _update_restart_progress_bar(_timer: float) -> void:
	if restart_progress_bar:
		restart_progress_bar.visible = _timer > 0.0
		restart_progress_bar.value = _timer / restart_threshold * 100.0
