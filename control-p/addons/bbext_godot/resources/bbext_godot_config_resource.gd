@tool
class_name BBExtGodotConfigResource
extends Resource


@export_enum("Folder (recommended)", "File .bbmodel") var input_type := 0
@export var input := ""
@export var output := ""
@export_enum("obj", "gltf", "gltf-three", "fbx") var extension := "gltf"
@export var scale := 0.0625
@export var model_scale := 0.0625

@export var split_by_texture := false
@export var split_by_all_declared_textures := false
@export var organize_by_model := false
@export_enum("file-name", "model-id") var organize_by_model_mode := "file-name"
@export var embed_textures := false
@export var export_groups_as_armature := false
@export var export_animations := false
@export var overwrite := false
@export var clean_output := false
@export var clean_output_godot := false

@export_dir var bbmodel_import_override_search_path := ""
@export var bbmodel_import_override_resources: PackedStringArray = PackedStringArray()
