#!/usr/bin/env bash
# Run in a disposable Xvfb display with a Linux test package unpacked at RoseStudio/.
set -euo pipefail
: "${DISPLAY:?Use xvfb-run to start the test on a private display}"
export RBX_NATIVE_OFFLINE=1 RBX_NATIVE_KEYRING=none RBX_STUDIO_FPS=15
export WGPU_BACKEND=vulkan XDG_SESSION_TYPE=x11 LIBGL_ALWAYS_SOFTWARE=1
export LANGUAGE=es_MX:es GPUI_X11_SCALE_FACTOR=1
unset RBX_API_KEY WAYLAND_DISPLAY
driver=(/usr/share/vulkan/icd.d/lvp_icd*.json)
test -f "${driver[0]}"
export VK_DRIVER_FILES="${driver[0]}" VK_ICD_FILENAMES="${driver[0]}"
out="$PWD/desktop-check"
mkdir -p "$out"
profile=$(mktemp -d)
export HOME="$profile" XDG_RUNTIME_DIR="$profile"
export XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache"
export XDG_DATA_HOME="$profile/data" XDG_STATE_HOME="$profile/state"
openbox >"$out/openbox.log" 2>&1 &
wm=$!
editor=""
cleanup() {
    if [[ -n "$editor" ]]; then kill "$editor" 2>/dev/null || true; fi
    kill "$wm" 2>/dev/null || true
}
trap cleanup EXIT

capture() {
    local name=$1 seconds=$2
    shift 2
    ./RoseStudio/rbxstudio --offline --verbose "$@" >"$out/$name.log" 2>&1 &
    editor=$!
    for ((step=0; step<seconds; step++)); do
        sleep 1
        if ! kill -0 "$editor" 2>/dev/null; then
            cat "$out/$name.log"
            return 1
        fi
    done
    xwininfo -root -tree >>"$out/$name.log"
    scrot -o "$out/$name.png"
    kill "$editor"
    wait "$editor" || true
    editor=""
}

capture home 12
capture editor 25 --quality 1 RoseStudio/examples/RoseCourtyard.rbxlx
/usr/bin/python3 - <<'PY'
from PIL import Image
for name in ("home", "editor"):
    with Image.open(f"desktop-check/{name}.png") as image:
        frame = image.convert("RGB")
        if len(set(frame.resize((120, 80)).getdata())) < 80:
            raise SystemExit(f"{name} appears blank")
        if name == "editor":
            patch = frame.crop((400, 200, 1200, 800))
            count = sum(r > 100 and r > g + 40 and b > g + 10 for r, g, b in patch.getdata())
            if count < 300:
                raise SystemExit("Expected rose petals in the editor viewport")
        print(f"{name} captured at {frame.size}")
PY
