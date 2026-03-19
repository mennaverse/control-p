@tool
class_name BBModelImportOverrideResource
extends Resource


@export var enabled := true
@export_file("*.bbmodel") var bbmodel_path := ""

# Empty: use global output root. Relative path: relative to global output root. res:// path: project-root relative.
@export var output_dir := ""

@export var use_meshes_light_baking := false
@export var meshes_light_baking: MeshInstance3D.GIMode = MeshInstance3D.GIMode.GI_MODE_DISABLED

@export var use_mesh_instance_gi_mode := false
@export var mesh_instance_gi_mode: MeshInstance3D.GIMode = MeshInstance3D.GIMode.GI_MODE_STATIC

@export var use_mesh_instance_layers := false
@export_flags_3d_render var mesh_instance_layers := 1

@export var use_mesh_instance_cast_shadow := false
@export var mesh_instance_cast_shadow: MeshInstance3D.ShadowCastingSetting = MeshInstance3D.ShadowCastingSetting.SHADOW_CASTING_SETTING_ON

@export var apply_to_all_nodes := true
# If apply_to_all_nodes is false, fill with node paths from the imported scene.
# You can type either "PATH:Root/Mesh" or just "Root/Mesh".
@export var node_paths: PackedStringArray = PackedStringArray()
