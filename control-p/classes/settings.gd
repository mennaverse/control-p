class_name Settings


# Internationalization
var language: String = "en-US"

# Graphics
var render_scaling: float = 1.0
var fullscreen: bool = true

# Audio
var master_volume: float = 1.0
var music_volume: float = 1.0
var sound_volume: float = 1.0

# Controls
var mouse_sensitivity: float = 1.0


func to_config(config: ConfigFile) -> void:
	config.set_value("internationalization", "language", language)

	config.set_value("graphics", "render_scaling", render_scaling)
	config.set_value("graphics", "fullscreen", fullscreen)

	config.set_value("audio", "master_volume", master_volume)
	config.set_value("audio", "music_volume", music_volume)
	config.set_value("audio", "sound_volume", sound_volume)

	config.set_value("controls", "mouse_sensitivity", mouse_sensitivity)


static func from_config(config: ConfigFile) -> Settings:
	var settings: Settings = Settings.new()

	settings.language = config.get_value("internationalization", "language", "en-US")

	settings.render_scaling = config.get_value("graphics", "render_scaling", 1.0)
	settings.fullscreen = config.get_value("graphics", "fullscreen", true)

	settings.master_volume = config.get_value("audio", "master_volume", 1.0)
	settings.music_volume = config.get_value("audio", "music_volume", 1.0)
	settings.sound_volume = config.get_value("audio", "sound_volume", 1.0)

	settings.mouse_sensitivity = config.get_value("controls", "mouse_sensitivity", 1.0)

	return settings
