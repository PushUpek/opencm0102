#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [ -z "${ODIN:-}" ]; then
  if command -v odin >/dev/null 2>&1; then
    ODIN="odin"
  elif [ -x "/opt/homebrew/bin/odin" ]; then
    ODIN="/opt/homebrew/bin/odin"
  else
    echo "Error: odin compiler not found in PATH or /opt/homebrew/bin/odin" >&2
    exit 1
  fi
fi

if ! command -v emcc >/dev/null 2>&1; then
  echo "Error: emcc (Emscripten SDK) not found in PATH." >&2
  echo "Install Emscripten: https://emscripten.org/docs/getting_started/downloads.html" >&2
  exit 1
fi

OUT_DIR="${OUT_DIR:-build/web}"
CACHE_DIR="${CACHE_DIR:-build/wasm-cache}"
RAYLIB_WASM_LIB="${RAYLIB_WASM_LIB:-$CACHE_DIR/libraylib.web.a}"
RAYLIB_REF="${RAYLIB_REF:-master}"

mkdir -p "$OUT_DIR" "$CACHE_DIR"

# 1. Build libraylib.web.a for PLATFORM_WEB if not already present (or cached by CI)
if [ ! -f "$RAYLIB_WASM_LIB" ]; then
  echo "==> Building raylib for WebAssembly (PLATFORM_WEB)..."
  RAYLIB_SRC="${RAYLIB_SRC:-$CACHE_DIR/raylib-src}"
  if [ ! -d "$RAYLIB_SRC/.git" ]; then
    rm -rf "$RAYLIB_SRC"
    git clone --depth 1 --branch "$RAYLIB_REF" https://github.com/raysan5/raylib.git "$RAYLIB_SRC"
  fi
  make -C "$RAYLIB_SRC/src" PLATFORM=PLATFORM_WEB -B -j"$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)"
  if [ -f "$RAYLIB_SRC/src/libraylib.web.a" ]; then
    cp "$RAYLIB_SRC/src/libraylib.web.a" "$RAYLIB_WASM_LIB"
  elif [ -f "$RAYLIB_SRC/src/libraylib.a" ]; then
    cp "$RAYLIB_SRC/src/libraylib.a" "$RAYLIB_WASM_LIB"
  else
    echo "Error: libraylib.web.a / libraylib.a not produced in $RAYLIB_SRC/src" >&2
    exit 1
  fi
fi

# 2. Compile Odin application to js_wasm32 object file
echo "==> Compiling OpenCM0102 (Odin -> js_wasm32 object)..."
"$ODIN" build src/app \
  -target:js_wasm32 \
  -build-mode:obj \
  -no-entry-point \
  -o:speed \
  -out:"$OUT_DIR/game.wasm.o"

# 3. Copy Odin JS runtime and IndexedDB storage layer
ODIN_ROOT="$("$ODIN" root)"
cp "$ODIN_ROOT/core/sys/wasm/js/odin.js" "$OUT_DIR/odin.js"
cp "web/storage.js" "$OUT_DIR/storage.js"

# 4. Link with Emscripten + raylib + C shims + JS bridge
echo "==> Linking WebAssembly bundle with emcc..."
emcc \
  web/main_web.c \
  web/vfs_web.c \
  "$OUT_DIR/game.wasm.o" \
  "$RAYLIB_WASM_LIB" \
  -o "$OUT_DIR/index.html" \
  --shell-file web/shell.html \
  --js-library web/bridge.js \
  -DPLATFORM_WEB \
  -O2 \
  -sUSE_GLFW=3 \
  -sFORCE_FILESYSTEM=1 \
  -sALLOW_MEMORY_GROWTH=1 \
  -sINITIAL_MEMORY=268435456 \
  -sSTACK_SIZE=4194304 \
  -sEXPORTED_FUNCTIONS='["_main","_web_on_game_files_ready","_web_on_save_imported"]' \
  -sEXPORTED_RUNTIME_METHODS='["FS","ccall","cwrap","UTF8ToString","stringToUTF8","HEAPU8"]' \
  -sERROR_ON_UNDEFINED_SYMBOLS=0 \
  -sWARN_ON_UNDEFINED_SYMBOLS=1

# Keep deployable directory clean (only web runtime assets)
rm -f "$OUT_DIR/game.wasm.o"

# Prevent GitHub Pages Jekyll processing
touch "$OUT_DIR/.nojekyll"

echo "==> Built WebAssembly bundle in $OUT_DIR/:"
ls -lh "$OUT_DIR/index.html" "$OUT_DIR/index.js" "$OUT_DIR/index.wasm" "$OUT_DIR/odin.js" "$OUT_DIR/storage.js"
