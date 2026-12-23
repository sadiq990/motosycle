# Tech stack

| Tool | Version | Status |
|---|---|---|
| Godot, standard build | 4.7.2 stable | In `Tools/godot/`, ignored by Git |
| Git | 2.50.0 | Installed |
| Claude Code | 2.1.341 | Installed |
| Python, Node.js | 3.11.9, 22.14.0 | Installed, not required |
| GitHub CLI | none | Optional |
| Xcode and macOS | none | Required for iOS builds |

## Installing Godot

Godot is a single file and needs no installer.

1. Download `Godot_v4.7.2-stable_win64.exe.zip` from the [official release](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable).
2. Compare its SHA-512 with `SHA512-SUMS.txt` on the same page.
3. Extract both files into `Tools/godot/`. An empty file named `_sc_` there keeps editor settings inside that folder.

The copy on this machine came from the user's Downloads folder and its checksum matched.

## Renderer

`mobile`, which uses Metal on iOS. It ran on this PC's GeForce GT 730 through Vulkan.

## iOS builds

Windows cannot produce a signed iOS build. There are two ways:

1. A Mac with Xcode. Simplest for testing on a device. Install Godot 4.7.2 with its export templates, then export with the `iOS` preset. It writes an Xcode project.
2. A cloud macOS runner. `.github/workflows/ios-check.yml` exports the game and compiles it for iPhone without signing. It starts when a tag that begins with `ios-check` is pushed, or by hand once the file is on the default branch. It has never been run, so expect to fix something the first time.

`GameProject/export_presets.cfg` holds a placeholder bundle identifier and no team. Its version must match `project.godot`, which a test checks.

A signed build needs an Apple Developer Program membership, which is paid. No signing file may ever be committed; `.gitignore` blocks the common types.
