#!/usr/bin/env bash
set -e

PROJECT_NAME="veilguardd"
BUILD_DIR="build"

echo "Cleaning and configuring..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

cmake .. -DCMAKE_BUILD_TYPE=Release

echo "Building..."
cmake --build .

echo "Build complete."
echo

EXECUTABLE="./${PROJECT_NAME}"
if [[ "$OSTYPE" == "darwin"* ]]; then
  EXECUTABLE="./${PROJECT_NAME}"  # macOS binary
fi

if [[ -f "$EXECUTABLE" ]]; then
  echo "▶️Running $EXECUTABLE"
  $EXECUTABLE
else
  echo "Executable not found."
fi
