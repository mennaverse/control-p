class_name Settings


var render_scaling: float = 1.0


func to_config(config: ConfigFile) -> void:
	config.set_value("graphics", "render_scaling", render_scaling)


static func from_config(config: ConfigFile) -> Settings:
	var settings: Settings = Settings.new()

	settings.render_scaling = config.get_value("graphics", "render_scaling", 1.0)

	return settings
