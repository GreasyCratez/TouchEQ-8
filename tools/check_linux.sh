#!/usr/bin/env bash
# TouchEQ 8: the extra checks that need Linux (or WSL), on top of python tools/build_all.py.
#
#   tools/check_linux.sh        DSP tests under ASan/UBSan, native .so, arm32 libc-import check, end-to-end test
#
# Run tools/build_all.py first (it makes the arm32 build this inspects). Needs g++, readelf and python3; zig from the
# SDK, from $ZIG, or ~/mftools/zigpkg/ziglang/zig. The SDK is two folders up (<sdk>/plugins/TouchEQ 8) or $MPC_SDK.
set -euo pipefail
PROJ="$(cd "$(dirname "$0")/.." && pwd)"
SDK="${MPC_SDK:-$(cd "$PROJ/../.." && pwd)}"
SLUG=toucheq-8
cd "$PROJ"
ZIG="${ZIG:-$(command -v zig || echo "$HOME/mftools/zigpkg/ziglang/zig")}"
[ -n "${PYLIB:-}" ] && export PYTHONPATH="$PYLIB${PYTHONPATH:+:$PYTHONPATH}"
[ -d "$HOME/mftools/pylib" ] && export PYTHONPATH="$HOME/mftools/pylib${PYTHONPATH:+:$PYTHONPATH}"
ZIGARG=(); [ -x "$ZIG" ] && ZIGARG=(--zig "$ZIG")
[ -f "$SDK/tools/build.py" ] || { echo "No MPC Plugin SDK at $SDK (set MPC_SDK)"; exit 1; }

echo "== DSP tests (ASan/UBSan)"
mkdir -p build/linux
g++ -std=c++17 -O1 -g -fsanitize=address,undefined -fno-omit-frame-pointer -Wall -Wextra -Wshadow -Werror \
    -Isrc tests/dsp_test.cpp -o build/linux/dsp_test_asan
./build/linux/dsp_test_asan > build/linux/dsp_test_asan.log || { cat build/linux/dsp_test_asan.log; exit 1; }
echo "ok"

echo "== arm32 imports that pass structs to libc (the DualBank fstat lesson)"
ARM32=$(find build -name "$SLUG-arm32.so" | head -1)
[ -n "$ARM32" ] || { echo "no arm32 build: run python tools/build_all.py first"; exit 1; }
if readelf --dyn-syms "$ARM32" | grep -E ' (fstat|stat|lstat|__fxstat|__xstat)' ; then
  echo "WARNING: struct-passing libc call in arm32 build"; else echo "none"; fi

echo "== native Linux .so"
(cd "$SDK" && python3 tools/build.py "$PROJ" --target native "${ZIGARG[@]}" >/dev/null)

echo "== end-to-end: the real plugin library publishes the curve and analyser the screen draws"
g++ -std=c++17 -O2 -Wall -I"$SDK/framework" -Isrc tests/plugin_e2e.cpp -ldl -lpthread -o build/linux/plugin_e2e
./build/linux/plugin_e2e "$PROJ/build/native/$SLUG.so"
echo "== all Linux checks passed"
