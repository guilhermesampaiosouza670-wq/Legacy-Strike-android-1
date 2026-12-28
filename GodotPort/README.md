# ECOS DE SANTA BRUMA — Godot Android Port

This is a separate Godot 4.8 / GDScript port. The Unity source archive remains unchanged at the repository root.

## Preserved source content

The no-license port workflow extracts the existing Unity source archive and copies its 25 original OBJ/MTL models, eight pixel textures, nine WAV files, and campaign JSON into this project before validation and export.

## Engine

- Godot 4.8 stable, standard build (GDScript; no .NET runtime).
- Android ARM64 test APK.
- Mobile-friendly GL Compatibility renderer.
- Landscape layout.
- No Unity license, Unity Hub, or PC is required from the player; the APK is built on GitHub Actions.

## Status

This port is an independent migration, not a converted Unity binary. Unity C# gameplay is reimplemented in GDScript and the 3D campaign is built at runtime. Build success is not equivalent to full gameplay/device QA. Do not label the port as final until it has been installed and tested on a physical Android device.

## Build

Run the Build Godot Android APK workflow in GitHub Actions. It extracts the preserved source archive, stages the original assets, imports the project with Godot headless, exports the ARM64 APK, and uploads it as an Actions artifact.
