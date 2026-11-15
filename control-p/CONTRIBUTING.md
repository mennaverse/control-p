# Contributing

This guide explains how to set up the project on a new machine and outlines the repository's main conventions.

## Project Structure

- `addons/` contains the Godot editor plugins and integrations used by the project, including func_godot and the legacy BBExt Godot plugin.
- `assets/` contains general art, audio, and font assets.
- `autoloads/` contains global managers registered as Godot autoloads, such as audio, player, level, and save managers.
- `classes/` contains shared data types and reusable scripts.
- `entities/` contains gameplay objects and their related scenes, scripts, and resources, organized by entity type.
- `i18n/` contains translation catalogs and localization data.
- `levels/` contains the Godot scenes and scripts that assemble playable levels.
- `main_scenes/` contains top-level scenes such as the main menu.
- `maps/` contains the editable TrenchBroom `.map` source files and their Godot import settings.
- `models/` contains Blender source models in `blends/`, along with model-related project assets. Use Blender for current model work. The Blockbench files in `bbmodels/` are retained for backward compatibility only.
- `resources/` contains shared resources and supporting scripts.
- `shaders/` contains custom Godot shaders.
- `shared_components/` contains reusable components shared across entities and scenes.
- `sprites/` contains sprite assets.
- `textures/` contains project textures and material resources used by levels.
- `trenchbroom/` contains the TrenchBroom game configuration, entity definitions, icon, and preview models.
- `project.godot` is the Godot project entry point and stores project settings, input mappings, and enabled editor plugins.
- `CREDITS.md` records attribution and license details for third-party assets.

Keep new files in the folder that owns them. For example, put global managers in `autoloads/`, shared types in `classes/`, and entity-specific behavior and resources alongside the corresponding entity in `entities/`.

## Requirements

- Git.
- Godot Engine 4.7.x. Use the same major and minor version as the project to avoid incompatibilities in resources and plugins.
- TrenchBroom if you plan to edit maps. Its configuration and supporting assets are in `trenchbroom/`.
- [Task](https://taskfile.dev/) CLI to run the tasks in `Taskfile.yml`.
- Gettext command-line utilities. `msgmerge` is required for the translation merge task; `msginit` is also needed if you initialize catalogs with `gettext-init`.

## Project Setup

1. Clone the repository and open `project.godot` with Godot 4.7.x.
2. Wait for the editor to import assets and index scripts before running the game.
3. The Godot addons enabled by the project are already included in `addons/`; they do not need to be downloaded separately.
4. Run the project from the editor to confirm that the main scene opens without errors.

Godot stores local import data in `.godot/`. Do not commit generated cache or machine-specific editor settings. Keep versioned import settings, such as the map `.import` files.

## TrenchBroom

The repository includes `trenchbroom/GameConfig.cfg`, `trenchbroom/ControlP.fgd`, the game icon, and the models used to preview entities. TrenchBroom needs a copy of the game profile in its user configuration directory to list it as a game:

- Windows: `%APPDATA%/TrenchBroom/games/ControlP/`
- macOS: `~/Library/Application Support/TrenchBroom/games/ControlP/`
- Linux: `~/.TrenchBroom/games/ControlP/`

Copy the contents of `trenchbroom/` into that directory. In TrenchBroom's game configuration preferences, set the game's path to the root of this repository (the directory containing `project.godot`). This makes both `textures/` and `trenchbroom/` available beneath the game path.

Open a map and use the Map Inspector's Mods section to add and enable the repository's `textures/` folder as a mod. Enable `trenchbroom/` as a mod as well when you need the entity preview models stored in `trenchbroom/models/`. No texture link or copy is needed. Open existing `.map` files from `maps/` in TrenchBroom. If `GameConfig.cfg` or `ControlP.fgd` changes, update the copy of the profile in TrenchBroom's user configuration directory as well.

## Maps and func_godot

func_godot is included in `addons/func_godot/` and enabled in the project. The `.map` files in `maps/` are the editable sources. Godot imports them through the func_godot importer and creates local resources used by scenes in `levels/`.

When editing a map:

1. Edit and save the original `.map` file in TrenchBroom.
2. Open or return to the project in Godot and wait for the map to be reimported.
3. Check the corresponding scene in `levels/` and verify the result in-game.

Do not manually edit imported resources as a replacement for the `.map` source. Keep `.map` sources and their `.map.import` settings under version control; do not commit the imported cache from `.godot/`.

## Translation Workflow

1. Add or update translatable text in the relevant scene and/or script.
2. In Godot, add the relevant scene and/or script to the POT Generation file list under **Project > Project Settings > Localization > POT Generation**.
3. Generate the translation template using **Project > Tools > Generate POT**. This updates `i18n.pot` with translatable text found in the selected files.
4. Run **Project > Tools > Export MsgIDs from Maps**. The project plugin scans `.map` files directly inside `maps/` and appends the unique values of their `emitters` properties to `i18n.pot`.
5. From the repository root, run `task gettext-merge`. This uses `msgmerge` to update `i18n/en_US.po` and `i18n/pt_BR.po` from the template while retaining existing translations.

Review the updated catalogs and fill in any new `msgstr` entries. The map export appends to `i18n.pot`, so generate the template first, then export map message IDs before running the merge task.

## Code Conventions

- Keep scripts and resources with the area that owns them: global logic in `autoloads/`, shared types and data in `classes/`, and entity behavior in the corresponding `entities/` folder.
- Follow the existing GDScript style: use `snake_case` for functions and variables, `PascalCase` for classes, explicit types when known, and return type annotations such as `-> void`.
- Prefer existing resources and utilities before introducing new abstractions or dependencies.
- Avoid absolute paths and machine-specific settings. Use `res://` paths in the project and keep external tool paths in local editor preferences.
- When changing a scene, resource, map, or import setting, open it in the editor and verify the affected workflow.

## Assets and Credits

When adding or replacing a third-party asset, update `CREDITS.md` in the same commit. At minimum, record the asset name, creator, source URL, license, destination path in the project, and whether the file is used in full or in part. Also note any processing or modification, following the existing entries in that file.

Only use assets whose licenses allow the intended use, and keep attribution with the project. Clearly identify the origin of assets made for the project if they are not original work by the contributor.
