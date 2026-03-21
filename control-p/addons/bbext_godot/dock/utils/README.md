# BBExt Dock Refactoring

## Overview
The original `dock.gd` file (~2000 lines) has been divided into multiple specialized files within the `utils/` folder, following the Single Responsibility Principle.

## File Structure

### Base Utilities (utils/)

#### `path_utils.gd` - Path Manipulation
- `to_project_res_path()` - Converts paths to res:// format
- `canonicalize_cli_path()` - Canonicalizes paths for CLI
- `resolve_bbext_executable()` - Resolves bbext executable path
- `float_to_arg()` - Converts float to CLI argument
- `build_shell_command()` - Builds shell command

#### `output_parser.gd` - JSON Parsing and Output
- `try_parse_json_line()` - Parses line as JSON
- `is_progress_json_line()` - Checks if it's a progress line
- `is_final_json_report()` - Checks if it's a final report
- `parse_json_from_output_lines()` - Extracts JSON from output
- `extract_successful_models_from_json()` - Extracts successful models
- `safe_array/dictionary/string_array()` - Safe Variant conversions

#### `ui_display.gd` - Display Manager
- `append_log()` - Adds message to log
- `append_status()` - Adds colored status
- `append_cli_output_line()` - Processes CLI output
- `display_json_result()` - Displays formatted JSON result

### Interface Managers

#### `ui_builder.gd` - Interface Builder
- `build_dynamic_ui()` - Creates all dynamic elements
- `add_labeled_row()` - Adds labeled row
- `create_line_edit_button_row()` - Creates input with button
- `create_dialog_line_edit_button_row()` - Creates dialog input
- `add_toggle()` - Adds checkbox
- `create_scale_spinbox()` - Creates scale spinbox

#### `dialog_manager.gd` - Dialog Manager
- `DialogPurpose` enumeration - Dialog types
- `open_bbext_dialog()` - Opens executable dialog
- `open_source_dialog()` - Opens input dialog
- `open_manifest_dialog()` - Opens manifest dialog
- `open_target_dialog()` - Opens output dialog
- `open_manifest_spec_*_dialog()` - Specialized dialogs

#### `manifest_spec_manager.gd` - Manifest/Spec Manager
- `setup_manifest_spec_dialog()` - Configures the dialog
- `open_manifest_spec_modal()` - Opens modal
- `get_manifest_spec_values()` - Returns dialog values

### Execution Managers

#### `command_executor.gd` - Command Executor
- `start_command_thread()` - Starts command thread
- `start_streaming_process()` - Starts process with streaming
- `is_command_thread_running()` - Checks if thread is running
- `wait_command_thread_result()` - Waits for result
- `_thread_execute_command()` - Executes command in thread
- `_thread_stream_command_with_pipe()` - Executes with pipe
- `get_stream_output_lines()` - Returns output lines

#### `config_manager.gd` - Configuration Manager
- `save_config()` - Saves configuration to file
- `load_config()` - Loads configuration from file
- `get_default_config_path()` - Returns default path
- `load_local_bbext_path()` - Loads bbext path from editor settings
- `save_local_bbext_path()` - Saves bbext path to editor settings

### Model and Override Managers

#### `bbmodel_collector.gd` - Model Collector
- `collect_target_bbmodels()` - Collects models for export
- `collect_bbmodels_from_directory()` - Collects from directory

#### `import_override_manager.gd` - Override Manager
- `build_effective_import_overrides()` - Builds effective overrides
- `find_override_for_bbmodel()` - Finds override for model
- `apply_override_to_import_file()` - Applies override to file
- `create_gltf_variant_for_override()` - Creates GLTF variant
- `find_override_resources_recursive()` - Finds resources

#### `file_operations.gd` - File Operations
- `move_generated_files_to_override_output()` - Moves generated files
- `_find_generated_model_file()` - Finds generated file
- `_move_file()` - Moves file with validation

#### `args_builder.gd` - Arguments Builder
- `validate_required_paths()` - Validates required paths
- `build_bbext_args()` - Builds arguments for BBExt
- `gather_common_args()` - Gathers common arguments from interface

### Main Script

#### `dock_refactored.gd` - The new refactored dock is here!
Replace the `dock.gd` code with this file or integrate gradually.

## Refactoring Benefits

✅ **Separation of Concerns** - Each class has a specific purpose
✅ **Reusability** - Utilities can be used in other contexts
✅ **Testability** - Smaller classes are easier to test
✅ **Maintainability** - More organized and understandable code
✅ **Scalability** - Easier to add new features
✅ **Reduced Complexity** - Main file reduced to ~500 lines

## How to Use

1. Keep the `utils/` folder inside `addons/bbext_godot/dock/`
2. Copy the content of `dock_refactored.gd` or rename the file
3. The refactoring is fully compatible with the original code

## Implementation Notes

- All classes use `class_name` for easy access
- Private methods start with `_`
- Callbacks are passed as `Callable` for decoupling
- States are maintained in manager instances
- The interface maintains 100% original functionality

## Next Steps (Optional)

- Add unit tests for each manager
- Create central event/signal class
- Extract constants to separate file
- Implement Observer pattern for UI updates
