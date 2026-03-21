# BBExt Dock Refactoring Architecture

## Diagrama de Dependências

```
┌─────────────────────────────────────────────────────────────────┐
│                  dock_refactored.gd (Principal)                 │
│                  ~500 linhas - Orquestra tudo                  │
└─────────────────────────────────────────────────────────────────┘
         ↓                    ↓                   ↓
    ┌────────────┐      ┌─────────────┐    ┌──────────────┐
    │ UI Manager │      │   Executor  │    │    Config    │
    └────────────┘      │  + Dialogs  │    │   Manager    │
         ↓              └─────────────┘    └──────────────┘
    ┌────────────────────────────┐              ↓
    │   UIBuilder                │      ┌──────────────────┐
    │   DialogManager            │      │ ConfigManager    │
    │   UIDisplay                │      └──────────────────┘
    │   ManifestSpecManager      │
    └────────────────────────────┘
             ↓                ↓
        ┌─────────┐    ┌──────────────┐
        │ PathUtils│   │ OutputParser │
        └─────────┘    │   (safe_*)   │
                       └──────────────┘


┌─────────────────────────────────────────────────────────────────┐
│           Camada de Execução de Comandos                        │
└─────────────────────────────────────────────────────────────────┘
         ↓                              ↓
    ┌─────────────────┐      ┌──────────────────────┐
    │CommandExecutor  │      │ ArgsBuilder          │
    │- Threads       │      │- Validação           │
    │- Streaming     │      │- Construção Args     │
    │- Exit Codes    │      │- Gather Common Args  │
    └─────────────────┘      └──────────────────────┘


┌─────────────────────────────────────────────────────────────────┐
│           Camada de Modelos e Overrides                         │
└─────────────────────────────────────────────────────────────────┘
         ↓                    ↓                   ↓
    ┌────────────┐     ┌──────────────┐    ┌──────────────┐
    │  BBModel   │     │   Import     │    │     File     │
    │ Collector  │     │  Override    │    │ Operations   │
    └────────────┘     │  Manager     │    └──────────────┘
                       └──────────────┘
```

## Data Flow - Generate Execution

```
User Clicks Generate
        ↓
dock_refactored._on_generate_pressed()
        ↓
┌─ args_builder.validate_required_paths() ─ Validates Input/Output
├─ bbmodel_collector.collect_target_bbmodels() ─ Lists files
├─ import_override_manager.build_effective_import_overrides() ─ Loads Overrides
├─ args_builder.build_bbext_args() ─ Builds CLI arguments
├─ BBExtPathUtils.build_shell_command() ─ Mounts command
│
└─ command_executor.start_streaming_process()
        ↓
    _thread_stream_command_with_pipe()
        ↓
┌─ Output captured line by line
├─ ui_display.append_cli_output_line() ─ Processes each line
│   └─ BBExtOutputParser.try_parse_json_line() ─ Detects JSON
│       └─ BBExtOutputParser.is_progress_json_line() ─ Shows progress
│
└─ When done: _handle_command_thread_result()
        ↓
┌─ BBExtOutputParser.extract_successful_models_from_json()
├─ file_operations.move_generated_files_to_override_output()
├─ ui_display.display_json_result() ─ Shows result
└─ _trigger_editor_reimport() ─ Reimports assets
```

## Data Flow - Configuration Save

```
User Clicks Save Config
        ↓
_on_save_config_pressed()
        ↓
_build_config_dictionary() ─ Collects UI values
        ↓
config_manager.save_config()
        ↓
┌─ If .tres file: _save_config_resource()
│  └─ Loads script resource
│  └─ Copies values to Resource
│  └─ ResourceSaver.save()
│
└─ If JSON: saves directly as JSON
```

## Class Structure

### Manager Hierarchy

```
BBExtUIBuilder
  ├─ Builds all UI components
  ├─ Returns dictionary with references
  └─ Used by: dock_refactored

BBExtDialogManager
  ├─ Manages FileDialog
  ├─ Enum DialogPurpose
  ├─ open_*_dialog() methods
  └─ Used by: dock_refactored

BBExtCommandExecutor
  ├─ Manages Threads
  ├─ Manages Streaming Process
  ├─ Stores output_lines
  └─ Used by: dock_refactored + _process()

BBExtConfigManager
  ├─ Save/Load .tres and .json
  ├─ Editor Settings integration
  └─ Used by: dock_refactored

BBExtArgsBuilder
  ├─ Path validation
  ├─ CLI arguments construction
  ├─ Gather common args
  └─ Used by: dock_refactored

BBExtUIDisplay
  ├─ append_log()
  ├─ append_status()
  ├─ display_json_result()
  └─ Used by: Various managers

BBModelCollector
  ├─ Collects recursive .bbmodel files
  └─ Used by: dock_refactored

BBExtImportOverrideManager
  ├─ Manages overrides
  ├─ Apply override to files
  ├─ Create GLTF variants
  └─ Used by: dock_refactored

BBExtFileOperations
  ├─ Move files with validation
  ├─ Find generated files
  └─ Used by: dock_refactored

BBExtManifestSpecManager
  ├─ Setup manifest/spec dialog
  ├─ Open modal
  ├─ Get values
  └─ Used by: dock_refactored
```

## Integration Points with Original

### Modified Signals
- `bbext_path_find_button.pressed` → `_on_bbext_find_pressed()`
- `run_mode_option.item_selected` → `_on_run_mode_selected()`
- `generate_button.pressed` → `_on_generate_pressed()`
- etc.

### Modified Variables
- Single instance of each manager
- UI components in dictionary
- Pending states in attributes

### Callbacks
- All callbacks are `Callable` for decoupling
- `append_log` passed as callback

## Patterns Used

1. **Manager Pattern** - Each aspect has its manager
2. **Dependency Injection** - Managers receive dependencies in init
3. **Callback Pattern** - Logging via callable
4. **Safe Conversions** - safe_dict, safe_array, etc.
5. **Single Responsibility** - Each class does one thing well
6. **State Encapsulation** - State within managers
