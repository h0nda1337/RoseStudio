# <img src="assets/icons/brand/rosestudio.svg" alt="" width="36"> RoseStudio

RoseStudio is an experimental fork of [rbx-native](https://github.com/chteau/rbx-native)
for working on Roblox places locally. It builds on the original project's Rust editor,
Luau runtime and wgpu viewer. This branch adds a session-only offline launch and
an original starter map. The [Linux x86-64 smoke test](https://github.com/h0nda1337/RoseStudio/actions/runs/48637436064)
passed with Mesa software Vulkan, including a Luau edit and both place formats.

## Open the courtyard

[Download RoseCourtyard.rbxlx](https://raw.githubusercontent.com/h0nda1337/RoseStudio/rosestudio/bootstrap/examples/rosestudio/RoseCourtyard.rbxlx)
or find it in [examples/rosestudio](examples/rosestudio). Open the file in a compatible
place editor and save your own copy. The courtyard uses 198 anchored parts and
one spawn. It contains no scripts, meshes or external asset links.

![Rose Courtyard with its arched gallery, planters and a rose above the fountain](docs/screenshots/rosestudio/courtyard.jpg)

*Blender preview made from the XML geometry and camera. Lighting and materials
will differ in the editor.*

From a source build, run `rbxstudio --offline` and choose **Home → New → Rose Courtyard**
(**Inicio → Nuevo → Patio de rosas**). This makes a fresh, untitled place.
The editor also accepts a local file path after the flag.

See the [build and test guide](ROSESTUDIO.md) for Linux, Windows and the headless
edit example. RoseStudio has no verified installer yet. The installation links in
the [original README](README.upstream.md) refer to upstream builds.

## Credits

Original rbx-native code © 2026 chteau, distributed under the [MIT license](LICENSE).
See [CREDITS.md](CREDITS.md) for third-party notices. RoseStudio is an independent
community project with no affiliation with or endorsement from Roblox Corporation.
