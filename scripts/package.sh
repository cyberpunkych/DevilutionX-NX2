#!/usr/bin/env bash
# Build an SD deploy tree under dist/deploy/.
# Proprietary MPQs are copied from a user-owned source tree — never committed.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NRO="${ROOT}/dist/DevilutionX-Switch2.nro"
DEPLOY="${ROOT}/dist/deploy"
APP_DIR="${DEPLOY}/switch/devilutionx"
# User-owned game files. Leave unset for an NRO-only tree.
ASSETS_SRC="${ASSETS_SRC:-}"
LINK_MODE="${LINK_MODE:-copy}" # copy | hardlink | symlink | none

cd "$ROOT"

if [[ ! -f "$NRO" ]]; then
  echo "package.sh: missing $NRO — run scripts/build.sh first." >&2
  exit 1
fi

rm -rf "$DEPLOY"
mkdir -p "$APP_DIR"

cp -f "$NRO" "${APP_DIR}/DevilutionX-Switch2.nro"
cp -f "$NRO" "${APP_DIR}/devilutionx.nro"

place_asset() {
  local src="$1" dest="$2"
  if [[ ! -f "$src" ]]; then
    echo "package.sh: skip missing asset: $src" >&2
    return 0
  fi
  case "$LINK_MODE" in
    symlink)  ln -sfn "$src" "$dest" ;;
    hardlink) ln -f "$src" "$dest" ;;
    copy)     cp -f "$src" "$dest" ;;
    none)     echo "package.sh: LINK_MODE=none — not placing $(basename "$src")" ;;
    *) echo "package.sh: bad LINK_MODE=$LINK_MODE" >&2; exit 1 ;;
  esac
}

if [[ -n "$ASSETS_SRC" && -d "$ASSETS_SRC" && "$LINK_MODE" != "none" ]]; then
  place_asset "${ASSETS_SRC}/diabdat.mpq" "${APP_DIR}/diabdat.mpq"
  place_asset "${ASSETS_SRC}/DIABDAT.MPQ" "${APP_DIR}/diabdat.mpq"
  place_asset "${ASSETS_SRC}/ru.mpq" "${APP_DIR}/ru.mpq"
  place_asset "${ASSETS_SRC}/pl.mpq" "${APP_DIR}/pl.mpq"
  place_asset "${ASSETS_SRC}/fonts.mpq" "${APP_DIR}/fonts.mpq"
  place_asset "${ASSETS_SRC}/hellfire.mpq" "${APP_DIR}/hellfire.mpq"
  place_asset "${ASSETS_SRC}/hfmonk.mpq" "${APP_DIR}/hfmonk.mpq"
  place_asset "${ASSETS_SRC}/hfmusic.mpq" "${APP_DIR}/hfmusic.mpq"
  place_asset "${ASSETS_SRC}/hfvoice.mpq" "${APP_DIR}/hfvoice.mpq"
  if [[ -f "${ASSETS_SRC}/diablo.ini" ]]; then
    place_asset "${ASSETS_SRC}/diablo.ini" "${APP_DIR}/diablo.ini"
  fi
else
  echo "package.sh: ASSETS_SRC unset or LINK_MODE=none — NRO-only deploy tree." >&2
  echo "Copy diabdat.mpq from your own Diablo install next to the NRO on the SD card." >&2
fi

cat > "${APP_DIR}/INSTALL.txt" <<'EOF'
DevilutionX Switch 2 — SD layout
================================

Copy this folder to the microSD card as:

  sdmc:/switch/devilutionx/

Required for full Diablo:
  - DevilutionX-Switch2.nro  (or devilutionx.nro)
  - diabdat.mpq             (from your owned Diablo install / CD / GOG)

Optional:
  - ru.mpq / pl.mpq / fonts.mpq
  - hellfire.mpq, hfmonk.mpq, hfmusic.mpq, hfvoice.mpq
  - diablo.ini              (language / settings)

Free UI assets are embedded in the NRO romfs for this build.
Proprietary MPQs must never be committed to git.

Launch: hold R on a native title to open the homebrew menu,
then run DevilutionX-Switch2.nro. Do not launch from album
(memory / keyboard limitations).
EOF

cat > "${DEPLOY}/MANIFEST.txt" <<EOF
DevilutionX Switch 2 deploy package
Generated: $(date -Iseconds)
NRO: ${APP_DIR}/DevilutionX-Switch2.nro
SHA-256: $(sha256sum "$NRO" | awk '{print $1}')
Size: $(stat -c%s "$NRO") bytes
ASSETS_SRC: ${ASSETS_SRC:-unset}
LINK_MODE: ${LINK_MODE}
EOF

echo
echo "Deploy tree: $DEPLOY"
find "$DEPLOY" -maxdepth 3 \( -type f -o -type l \) -printf '%y %s %p\n' | sort
sha256sum "${APP_DIR}/DevilutionX-Switch2.nro"
