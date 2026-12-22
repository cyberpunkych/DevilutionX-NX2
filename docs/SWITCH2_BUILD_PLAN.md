# Switch 2 build plan

**Status:** Host NRO recipe **enabled** (`./scripts/build.sh`).

## Isolated recipe (implemented)

1. **Container:** Reuse local `ounce-devkit` image (`--network=host`; no prune).
2. **Mount:** `-v "$PWD:/build/devilutionx-switch2" -w /build/devilutionx-switch2`
3. **Build dir:** `build-switch2/` (gitignored).
4. **Toolchain:** `source $DEVKITPRO/switch2vars.sh` +  
   `-DCMAKE_TOOLCHAIN_FILE=/opt/devkitpro/libounce/cmake/Switch2.cmake`
5. **SDL:** Stock `switch-sdl2` 2.28.5 + OunceVK via switch2 portlibs (same class as sdl2-hello).
6. **Flags:** `NONET=ON`, `DEVILUTIONX_SYSTEM_LIBFMT=OFF`, `BUILD_TESTING=OFF`;  
   upstream `switch.cmake` keeps `BUILD_ASSETS_MPQ=OFF` (assets → romfs).
7. **Assets:** Proprietary MPQs via `scripts/package.sh` into `dist/deploy/` only.

## Scripts

| Script | Behavior |
| --- | --- |
| `scripts/build.sh` | Docker configure + build → `dist/DevilutionX-Switch2.nro` |
| `scripts/check-nro.sh` | Structural `HOMEBREW`/`NRO0` + optional aarch64 ELF |
| `scripts/package.sh` | kaiHEN SD tree under `dist/deploy/switch/devilutionx/` |

## Exit criteria

- [x] Cross-configure + compile in isolated container
- [x] Link produces NRO (libounce `-lnx`, SDL2 + EGL stack)
- [x] No shared pacman `-Syu` / image overwrite required
- [x] Failure modes logged in `BUILD_LOG.md`
- [x] On-device Diablo verification (`docs/HARDWARE_TEST.md`)
