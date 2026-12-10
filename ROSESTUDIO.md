# RoseStudio development guide

The working branch is `rosestudio/bootstrap`. The fork keeps `dev` as the upstream
baseline. The Cargo target is still `rbxstudio`. Some menus, settings folders,
package identifiers and tools still use upstream names. Use a test profile if you
also use rbx-native.

## First launch

Build with Rust 1.96 or newer. The first build needs internet access to fetch
Cargo packages and Git dependencies. The examples opt out of embedding optional
external programs such as luau-lsp. Leave `RBX_NATIVE_RELEASE` unset.

On Windows, install the MSVC C++ build tools and run in PowerShell from the repo root.

```powershell
$env:RBX_BUNDLE_PROGRAMS = "0"
cargo fetch --locked
cargo build --release --frozen -p rbx_studio --bin rbxstudio
.\target\release\rbxstudio.exe --offline
```

On Debian or Ubuntu with X11, use the following commands from the repo root.

```sh
sudo apt-get install build-essential pkg-config libxkbcommon-x11-dev libx11-xcb-dev libssl-dev libfontconfig1-dev
cargo fetch --locked
RBX_BUNDLE_PROGRAMS=0 cargo build --release --frozen -p rbx_studio --bin rbxstudio
target/release/rbxstudio --offline
```

In a Linux test package, extract the tarball and launch `./rbxstudio --offline`
from its RoseStudio directory.

### Offline scope

`--offline` sets the existing `RBX_NATIVE_OFFLINE=1` override before startup
tasks. It skips account setup and automatic session restoration, suppresses
startup presence integrations and keeps the editor's external HTTP gate closed.
The flag leaves the saved network preference unchanged. A normal launch uses the
saved setting. Combining `--offline` with `--setup` is a usage error.

This is an application setting. Local services, plugins and configured MCP tools
can still run. Use OS-level network isolation if you require it. An existing place
can reference assets that are absent from your cache. The included courtyard uses
only local primitives, so it does not need a prewarmed cache.

## Test a local edit

The XML, the Home tile and the tests use the same map. Run the fixture check with
Python 3.9+ and its standard library. It checks references, sizes, rotations,
the camera, the spawn and the edit target.

```sh
python3 scripts/check-rose-example.py
```

To build the editor, viewer and parser tools, run the Rust tests, and validate
a 960 × 540 offscreen capture on Mesa lavapipe, install the Linux build dependencies
above and run the following.

```sh
sudo apt-get install libvulkan1 mesa-vulkan-drivers python3-pil
bash scripts/rose-linux.sh
```

The script uses a fresh directory under `target/rose-linux` and an empty test profile.
It checks the editor's help without opening a window. It then inspects the XML,
edits the heart of the rose with Luau, saves a binary place, checks both codecs,
reopens the saved file, and renders the result with the native viewer. The screenshot
check requires a CPU Vulkan adapter, a valid PNG and visible rose tones. A passing
viewer check does not test the GPUI window or guarantee fidelity to Roblox Studio.

Use `--skip-build` to reuse existing release binaries or `--package` with
`cargo-about` installed to bundle the tools, example and license notices.
For a manual dry run, omit `--out`. The original file remains unchanged.

```sh
export RBX_NATIVE_OFFLINE=1 RBX_NATIVE_KEYRING=none
target/release/rbxlua examples/rosestudio/RoseCourtyard.rbxlx examples/rosestudio/edit.luau --print-changes
```

## Linux test record

[Linux run 2](https://github.com/h0nda1337/RoseStudio/actions/runs/48637436064)
built commit `e54daeb4` on Ubuntu 24.04. The two targeted unit tests and four
CLI tests passed. The Luau edit survived XML and binary round trips. The 960 × 540
offscreen frame used llvmpipe on Vulkan. The tarball's SHA-256 is
`5bf9547b64b499ae0cc26dd654e1ecd8f798a40065fc1eac606cfc7652848b20`.

The separate desktop check downloads the latest successful RoseStudio Linux
package built by a push to the same branch. Its summary identifies the binary's
source commit. It runs Home and the courtyard on a disposable Xvfb display with
Mesa lavapipe, then saves the frames and window logs for visual inspection.
Rebuild the Linux package first if the previous artifact has expired.

## Next checks

- Check the Windows build and the Home tile in English and Spanish.
- Evaluate software OpenGL support separately and record any renderer limits.
- Separate product settings and packaging from upstream before a public release.
- Build on the existing permission model for optional local agent tools.

## Long-term direction: migrate from Rust to C

Keep the current editor as a reference until the native build, local editing and
offscreen capture work reliably. The long-term goal is a C implementation. The
migration can start after that baseline is stable.

1. **Start with one operation.** Port `rbx_pixels::swap_red_blue` to C. Use a
   caller-owned byte buffer and its length. Check that conversion preserves alpha
   and leaves trailing bytes intact. Compare both implementations byte for byte
   on empty, partial and full frames using the [existing cases](crates/rbx_pixels/src/tests.rs).
2. **Replace one component at a time.** Use a small C ABI during the transition.
   Define data layout, size limits, error handling and who releases each buffer
   before moving an operation. Test Linux and Windows builds with memory checks.
3. **Prove file compatibility.** Open Rose Courtyard, edit the heart, save and
   reopen both XML and binary places. Compare hierarchy, camera references, sizes,
   transforms, colors and Luau results. Add more fixtures before replacing the
   general place codecs.
4. **Revisit the window and renderer last.** GPUI and wgpu are Rust dependencies.
   Evaluate C alternatives for each against the same editing tasks and camera
   views. Track remaining Rust dependencies explicitly until the build can run
   without a Rust toolchain.

Preserve upstream history, [LICENSE](LICENSE), and [third-party credits](CREDITS.md).
Keep proprietary Roblox assets, binaries and account data out of the repository.
