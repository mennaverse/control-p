class_name StatusEffectIndicator
extends TextureRect


func set_icon(icon: Texture2D) -> void:
    texture = icon


func set_remaining_ratio(ratio: float) -> void:
   material.set_shader_parameter("height", clampf(ratio, 0.0, 1.0))