#!/usr/bin/env bash
# Build the Linux editor and check a local edit through the offscreen viewer.
set -euo pipefail
cd "$(dirname "$0")/.."

build=true
package=false
for arg in "$@"; do
    case "$arg" in
        --skip-build) build=false ;;
        --package) package=true ;;
        *) echo "Usage: bash scripts/rose-linux.sh [--skip-build] [--package]" >&2; exit 2 ;;
    esac
done

export CARGO_TARGET_DIR="$PWD/target"
bin="$CARGO_TARGET_DIR/release"
example="$PWD/examples/rosestudio"
mkdir -p "$CARGO_TARGET_DIR/rose-linux"
out=$(mktemp -d "$CARGO_TARGET_DIR/rose-linux/run.XXXXXX")
echo "Results: $out"

if "$build"; then
    unset RBX_NATIVE_RELEASE
    export RBX_BUNDLE_PROGRAMS=0
    cargo fetch --locked
    cargo build --release --frozen -p rbx_studio -p rbx_viewer -p rbx_parser_cli \
        --bin rbxstudio --bin rbxview --bin rbxdump --bin rbxlua
    cargo test --release --frozen -p rbx_studio --bin rbxstudio rose_courtyard \
        2>&1 | tee "$out/tests.log"
    grep -Eq 'test result: ok\. [1-9][0-9]* passed' "$out/tests.log"
    RBX_NATIVE_OFFLINE=1 cargo test --release --frozen -p rbx_studio --test cli \
        2>&1 | tee "$out/cli.log"
fi

(
    cd "$out"
    # Start with an empty cache. A developer's saved key or asset must not mask a failure.
    unset RBX_API_KEY DISPLAY WAYLAND_DISPLAY
    export HOME="$out/home" XDG_RUNTIME_DIR="$out/runtime"
    export XDG_CONFIG_HOME="$HOME/.config" XDG_CACHE_HOME="$HOME/.cache"
    export XDG_DATA_HOME="$HOME/.local/share" XDG_STATE_HOME="$HOME/.local/state"
    mkdir -m 700 "$HOME" "$XDG_RUNTIME_DIR"
    export RBX_NATIVE_OFFLINE=1 RBX_NATIVE_KEYRING=none
    "$bin/rbxstudio" --help > editor-help.txt
    grep -F RoseStudio editor-help.txt
    grep -F -- '--offline' editor-help.txt
    "$bin/rbxdump" "$example/RoseCourtyard.rbxlx" > before.txt
    "$bin/rbxlua" "$example/RoseCourtyard.rbxlx" "$example/edit.luau" \
        --out edited.rbxl --print-changes | tee changes.txt
    "$bin/rbxdump" --roundtrip edited.rbxl > roundtrip.txt
    "$bin/rbxlua" edited.rbxl "$example/verify.luau" --out reopened.rbxlx
    "$bin/rbxlua" reopened.rbxlx "$example/verify.luau"

    # Mesa has shipped both lvp_icd.json and architecture-specific filenames.
    export WGPU_BACKEND=vulkan
    unset VK_DRIVER_FILES VK_ICD_FILENAMES
    for icd in /usr/share/vulkan/icd.d/lvp_icd.{json,"$(uname -m)".json}; do
        if [[ -f "$icd" ]]; then
            export VK_DRIVER_FILES="$icd" VK_ICD_FILENAMES="$icd"
            break
        fi
    done
    if [[ -z "${VK_DRIVER_FILES:-}" ]]; then
        echo "Mesa lavapipe missing. Install mesa-vulkan-drivers." >&2
        exit 1
    fi
    "$bin/rbxview" edited.rbxl --screenshot courtyard.png --size 960x540 \
        --quality 1 --clock-time 14 --no-textures --no-materials \
        --eye 18,18,33 --look-at 0,3,0 2>&1 | tee viewer.log
    grep -Eiq 'rbxview: (llvmpipe|lavapipe).* on Vulkan \(Cpu\)' viewer.log || {
        echo "Expected the Mesa software Vulkan adapter. Check viewer.log." >&2
        exit 1
    }
    if grep -Eiq 'rbxview: GPU (error|device lost)' viewer.log; then
        echo "Renderer reported a GPU failure. Check viewer.log." >&2
        exit 1
    fi
    "${ROSE_PYTHON:-python3}" - <<'PY'
from PIL import Image

with Image.open("courtyard.png") as image:
    if image.format != "PNG" or image.size != (960, 540):
        raise SystemExit("Unexpected screenshot format or dimensions")
    pixels = image.convert("RGBA").getdata()
    rose = sum(a > 127 and r > 85 and r > g + 30 and b > g + 8 for r, g, b, a in pixels)
    if rose < 100:
        raise SystemExit(f"Expected rose geometry, only {rose} matching pixels")
    print(f"Screenshot passed with {rose} rose pixels")
PY
)

if "$package"; then
    # Keep Cargo's home outside the isolated editor session.
    dest="$out/RoseStudio"
    mkdir "$dest"
    cp "$bin"/{rbxstudio,rbxview,rbxdump,rbxlua} LICENSE "$dest/"
    cp -R "$example" "$dest/examples"
    cp ROSESTUDIO.md "$dest/"
    bash .github/release/notices.sh "$dest"
    # The upstream template describes optional programs omitted from this build.
    sed '/^<p>The Rust crates/,/<\/p>/d' .github/release/about.hbs > "$out/notices.hbs"
    cargo about generate --config .github/release/about.toml --manifest-path Cargo.toml \
        -o "$dest/THIRD-PARTY-LICENSES.html" "$out/notices.hbs"
    tar -C "$out" -czf "$out/RoseStudio-linux.tar.gz" RoseStudio
fi
echo "Linux smoke test passed. Results in $out"
