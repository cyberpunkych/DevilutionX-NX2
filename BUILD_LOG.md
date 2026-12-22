# Build log — DevilutionX Switch 2

**Verification levels**

| Level | Meaning | Status |
| --- | --- | --- |
| 0 — source baseline imported | Upstream 1.5.5 + Switch 2 scripts | Done |
| 1 — cross-configure / compile | ounce-devkit Docker build | Done |
| 2 — NRO produced | Host-built homebrew | Done |
| 3 — on-device Diablo | kaiHEN + owned MPQs | Hardware run reported as working |

## Toolchain

| Component | Version / identity |
| --- | --- |
| Docker image | `ounce-devkit:latest` (user-provided; this repo ships no SDK files) |
| CMake toolchain | `/opt/devkitpro/libounce/cmake/Switch2.cmake` |
| Backend | SDL `VIDEO_DRIVER_SWITCH` → EGL → OunceVK GLES |

## Recipe

```sh
./scripts/build.sh
./scripts/check-nro.sh dist/DevilutionX-Switch2.nro build-switch2/devilutionx.elf
./scripts/package.sh
```

CMake flags (inside the container):

- `-DCMAKE_TOOLCHAIN_FILE=/opt/devkitpro/libounce/cmake/Switch2.cmake`
- `-DCMAKE_BUILD_TYPE=Release`
- `-DNONET=ON`
- `-DDEVILUTIONX_SYSTEM_LIBFMT=OFF`
- `-DBUILD_TESTING=OFF`

Upstream `CMake/platforms/switch.cmake` still applies (`NINTENDO_SWITCH` / `NINTENDO_SWITCH2`).

## Notes

- `dist/` is used for packaged NROs. CMake treats `dist/` as a source distribution only when `dist/CMakeLists.txt` is present.
- `randombytes_switchrandom_init()` is compiled only when `PACKET_ENCRYPTION` is on, so `NONET=ON` links.
- Build output lives in `build-switch2/` (gitignored). `dist/*.nro` is gitignored.
- Proprietary MPQs stay outside git. `scripts/package.sh` copies them only when `ASSETS_SRC` points at a user-owned folder.
