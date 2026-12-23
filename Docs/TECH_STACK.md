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

Windows cannot produce a signed iOS build. Options for Phase 6:

1. A Mac with Xcode. Simplest for testing on a device.
2. A cloud macOS runner, such as GitHub Actions or Codemagic. Costs and limits must be checked first.

Both need an Apple Developer Program membership, which is paid. No signing file may ever be committed; `.gitignore` blocks the common types.
