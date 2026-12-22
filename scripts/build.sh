#!/usr/bin/env bash
# Cross-compile DevilutionX for Switch 2 and write dist/DevilutionX-Switch2.nro.
# Requires Docker image ounce-devkit:latest. Does not ship SDK credentials.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${OUNCE_DEVKIT_IMAGE:-ounce-devkit:latest}"
BUILD_DIR="${BUILD_DIR:-build-switch2}"
JOBS="${JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)}"

cd "$ROOT"

if ! command -v docker >/dev/null 2>&1; then
  echo "scripts/build.sh: docker is required." >&2
  exit 1
fi

if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
  echo "scripts/build.sh: docker image $IMAGE not found." >&2
  echo "Provide a local Switch 2 SDK image tagged ounce-devkit:latest." >&2
  exit 1
fi

mkdir -p "$ROOT/$BUILD_DIR"
# Note: do not create dist/ before cmake — dist/CMakeLists.txt marks SRC_DIST.

HOST_UID="$(id -u)"
HOST_GID="$(id -g)"

docker run --rm --network=host \
  -v "$ROOT:/build/devilutionx-nx2" \
  -w /build/devilutionx-nx2 \
  -e "BUILD_DIR=$BUILD_DIR" \
  -e "JOBS=$JOBS" \
  -e "HOST_UID=$HOST_UID" \
  -e "HOST_GID=$HOST_GID" \
  "$IMAGE" \
  bash -lc '
    set -euo pipefail
    trap '\''chown -R "$HOST_UID:$HOST_GID" "$BUILD_DIR" dist 2>/dev/null || true'\'' EXIT
    source /opt/devkitpro/switch2vars.sh
    cmake -S . -B "$BUILD_DIR" \
      -DCMAKE_TOOLCHAIN_FILE=/opt/devkitpro/libounce/cmake/Switch2.cmake \
      -DCMAKE_BUILD_TYPE=Release \
      -DNONET=ON \
      -DDEVILUTIONX_SYSTEM_LIBFMT=OFF \
      -DBUILD_TESTING=OFF
    cmake --build "$BUILD_DIR" -j "$JOBS"
  '

NRO_SRC=""
for candidate in \
  "$ROOT/$BUILD_DIR/devilutionx.nro" \
  "$ROOT/$BUILD_DIR/DevilutionX.nro"
do
  if [[ -f "$candidate" ]]; then
    NRO_SRC="$candidate"
    break
  fi
done

if [[ -z "$NRO_SRC" ]]; then
  NRO_SRC="$(find "$ROOT/$BUILD_DIR" -maxdepth 2 -name "*.nro" -type f -printf "%T@ %p\n" 2>/dev/null | sort -nr | head -1 | cut -d" " -f2- || true)"
fi

if [[ -z "${NRO_SRC}" || ! -f "$NRO_SRC" ]]; then
  echo "ERROR: no NRO produced under $BUILD_DIR" >&2
  exit 1
fi

mkdir -p "$ROOT/dist"
cp -f "$NRO_SRC" "$ROOT/dist/DevilutionX-Switch2.nro"
echo
echo "Artifact: $ROOT/dist/DevilutionX-Switch2.nro"
ls -la "$ROOT/dist/DevilutionX-Switch2.nro"
sha256sum "$ROOT/dist/DevilutionX-Switch2.nro"
echo "A rebuild is not expected to match a published NRO SHA-256 byte for byte."
