extends Node


const SETTINGS_FILE_PATH: String = "user://settings.cfg"

var settings: Settings


func _ready() -> void:
	load_settings()


func save_settings() -> void:
	var config: ConfigFile = ConfigFile.new()

	settings.to_config(config)

	config.save(SETTINGS_FILE_PATH)

	apply_settings()


func load_settings() -> void:
	var config: ConfigFile = ConfigFile.new()
	var err: int = config.load(SETTINGS_FILE_PATH)
	if err == OK:
		settings = Settings.from_config(config)
	else:
		settings = Settings.new()
		settings.to_config(ConfigFile.new())


func apply_settings() -> void:
	TranslationServer.set_locale(settings.language)
	get_viewport().scaling_3d_scale = settings.render_scaling

	if settings.fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Master"), settings.master_volume)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Music"), settings.music_volume)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("SFX"), settings.sound_volume)
	PlayerManager.mouse_sensitivity = settings.mouse_sensitivity
