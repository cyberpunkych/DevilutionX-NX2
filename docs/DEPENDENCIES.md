# Dependencies — DevilutionX Switch 2 port

**Upstream pin:** DevilutionX **1.5.5** (`7223eeac9e8274fbf665b4de86fda26d3b22c52f`)  
**Status:** Host NRO builds via libounce `Switch2.cmake`.

---

## 1. Host / SDK

| Component | Identity | Notes |
| --- | --- | --- |
| Docker image | `ounce-devkit:latest` | User-provided. This repository does not ship SDK files or credentials. |
| libounce | Via the ounce-devkit image | libnx-compatible; link as `-lnx` |
| OunceVK | Via the ounce-devkit image | EGL / GLESv2 / Vulkan for Switch 2 |
| switch-sdl2 | Stock Switch portlibs in that image | VIDEO_DRIVER_SWITCH → NWindow + EGL → OunceVK |
| CMake toolchain | `/opt/devkitpro/libounce/cmake/Switch2.cmake` | Sets `NINTENDO_SWITCH` and `NINTENDO_SWITCH2` |

---

## 2. Upstream DevilutionX Switch 1 packages

From `Packaging/switch/packages.txt` (tag 1.5.5):

```
switch-mesa
switch-glad
switch-glm
switch-libpng
switch-sdl2
switch-libsodium
libnx
devkitA64
general-tools
switch-tools
switch-bzip2
```

CMake platform overrides (`CMake/platforms/switch.cmake`):

- Vendored / forced: `DEVILUTIONX_SYSTEM_SDL_IMAGE=OFF`, `DEVILUTIONX_SYSTEM_LIBSODIUM=OFF`
- `DISABLE_ZERO_TIER=ON`, `BUILD_TESTING=OFF`, `BUILD_ASSETS_MPQ=OFF`
- `DEVILUTIONX_GAMEPAD_TYPE=Nintendo`, `PREFILL_PLAYER_NAME=ON`, `NOEXIT=ON`

---

## 3. CMake dependency graph (engine)

From `CMake/Dependencies.cmake`:

| Dependency | Role | Switch 2 note |
| --- | --- | --- |
| zlib | Compression | System or `3rdParty/zlib` |
| bzip2 | MPQFS | Needed if MPQ support on |
| Lua 5.4 + sol2 | Scripting | Bundle if missing in portlibs |
| SDL2 | Video/audio/input | Stock `switch-sdl2` via ounce-devkit |
| SDL_image | Images | Often built from source on Switch |
| SDL_audiolib | Audio | From source |
| libsodium | Packet encryption | From source on Switch cmake |
| libsmackerdec | Video codecs | Vendored |
| mpqfs | MPQ | Vendored when `SUPPORTS_MPQ` |
| SheenBidi | BiDi text | System or vendored |
| unordered_dense / magic_enum | Headers | Vendored fallbacks |
| asio | TCP multiplayer | Optional; Switch stubs under `platform/switch/asio` |
| libzt (ZeroTier) | Multiplayer | Disabled on Switch cmake |
| googletest / benchmark | Tests | Off when cross-compiling |

The published Switch 2 NRO is built with `NONET=ON`.

---

## 4. Runtime game data (user-supplied — never git)

| Asset | Required | Source |
| --- | --- | --- |
| `diabdat.mpq` | Yes for full Diablo | Owned CD / GOG install |
| Hellfire MPQs | Optional | Owned Hellfire |
| `ru.mpq` / `pl.mpq` / `fonts.mpq` | Optional | [devilutionx-assets](https://github.com/diasurgical/devilutionx-assets) |
| Free UI assets | Yes | Embedded in this NRO romfs (`BUILD_ASSETS_MPQ=OFF`) |

---

## 5. Build layout

```
DevilutionX-NX2/
  build-switch2/          # CMake out-of-tree (gitignored)
  dist/DevilutionX-Switch2.nro
  dist/deploy/switch/devilutionx/   # SD tree (gitignored)
  scripts/build.sh
  scripts/check-nro.sh
  scripts/package.sh
```

**SDL2 graphics path:** stock `switch-sdl2` → `VIDEO_DRIVER_SWITCH` → NWindow + EGL → OunceVK. DevilutionX uses `SDL_CreateRenderer` + streaming texture (`Source/utils/display.cpp`).

**Controller:** `DEVILUTIONX_GAMEPAD_TYPE=Nintendo` + joy button defines in `CMake/platforms/switch.cmake`.

**Audio:** `SDL_audiolib` from source.

**Saves / config:** `SDL_GetPrefPath("diasurgical", "devilution")` (`Source/utils/paths.cpp`); optional `diablo.ini` beside the NRO.

`scripts/package.sh` copies user-owned files into `dist/deploy/` only when `ASSETS_SRC` is set.
