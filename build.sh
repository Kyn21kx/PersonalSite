#!/bin/bash

set -e

EMSDK_PATH="../emsdk"
CLAY_PATH="third_party/clay/include"
RAYLIB_PATH="third_party/raylib/include"
RAYLIB_LIB_PATH="third_party/raylib/lib/libraylib.a"

EMCC="$EMSDK_PATH/upstream/emscripten/emcc"

SRC_FILES="src/main.cpp"

INCLUDE_PATHS="-I$CLAY_PATH -I$RAYLIB_PATH"

$EMCC $SRC_FILES $INCLUDE_PATHS -o index.html $RAYLIB_LIB_PATH -Os -Wall -std=c++20 -DPLATFORM_WEB -s USE_GLFW=3 -s ASYNCIFY -s NO_FILESYSTEM=1
