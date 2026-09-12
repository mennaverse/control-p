extends Node


const SETTINGS_FILE_PATH: String = "user://settings.cfg"

var settings: Settings


func _ready() -> void:
	load_settings()


func save_settings() -> void:
	var config: ConfigFile = ConfigFile.new()

	settings.to_config(config)

	config.save(SETTINGS_FILE_PATH)

	get_viewport().scaling_3d_scale = settings.render_scaling


func load_settings() -> void:
	var config: ConfigFile = ConfigFile.new()
	var err: int = config.load(SETTINGS_FILE_PATH)
	if err == OK:
		settings = Settings.from_config(config)
	else:
		settings = Settings.new()
		settings.to_config(ConfigFile.new())
