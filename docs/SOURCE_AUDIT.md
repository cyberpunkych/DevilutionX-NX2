# DevilutionX Source Audit — Switch 1 release vs upstream

**Audit date:** 2026-12-22 (Europe/Moscow)  
**Auditor scope:** Read-only inspection of the downloaded Switch port; no execution or modification of release binaries/assets.  
**Upstream:** [diasurgical/DevilutionX](https://github.com/diasurgical/DevilutionX)

---

## 1. Downloaded release inventory

**Path audited:** a user-owned Switch 1 DevilutionX download used only as a reference for filenames and versions. Those MPQs, NSP files, and the prebuilt NRO are not part of this repository.

| Path | Role | Size (approx.) | Notes |
| --- | --- | --- | --- |
| `devilutionx-switch/devilutionx.nro` | Homebrew executable | 20 887 823 B | NRO magic `HOMEBREW`/`NRO0`; **not** for git |
| `devilutionx-switch/devilutionx.mpq` | Engine assets MPQ | ~5.3 MiB | Free DevilutionX assets; still keep out of this port repo |
| `devilutionx-switch/diabdat.mpq` | **Proprietary** Diablo data | ~493 MiB | Blizzard/GOG game data — **never commit** |
| `devilutionx-switch/ru.mpq` | Russian voice pack | ~33 MiB | Official asset pack (diasurgical/devilutionx-assets); not source |
| `devilutionx-switch/CharisSILB.ttf` | Font | ~1.5 MiB | OFL; shipped with release |
| `devilutionx-switch/LICENSE*` | Licenses | small | Unlicense-style root LICENSE + SDL/zlib/OFL/CC-BY |
| `devilutionx-switch/README.txt` | Install / controls | 3158 B | Matches upstream `Packaging/switch/README.txt` |
| `devilutionx-switch/README-SDL.txt` | SDL zlib notice | small | Stock SDL distribution note |
| `Diablo-devilutionx_[058E630A38C70000].nsp` | Title installer | ~371 KiB | PFS0; title id `058E630A38C70000`; **proprietary packaging — not for git** |
| `Additional Expansion Pack Hellfire/*.mpq` | Hellfire MPQs | ~165 MiB total | `hellfire.mpq`, `hfmonk.mpq`, `hfmusic.mpq`, `hfvoice.mpq` — **proprietary** |
| `Russian Text INI Settings/.../diablo.ini` | Config | 903 B | Sets `[Language] Code=ru` + graphics/audio defaults |

### Localization

- **English:** Built into engine + `devilutionx.mpq` / base game strings.
- **Russian:** `ru.mpq` present; `diablo.ini` forces `Code=ru`. NetMsg hotkeys in the INI use transliterated Russian phrases.
- README also documents optional CJK `fonts.mpq` and Polish `pl.mpq` from [devilutionx-assets](https://github.com/diasurgical/devilutionx-assets) (not in this download).

### Config highlights (`diablo.ini`)

- Graphics: 640×480, fullscreen, upscale, fit-to-screen, scaling quality 2, VSync on.
- Language: `ru`.
- Controller mapping empty (defaults); deadzone `0.07`.

---

## 2. Version identification (Switch 1 NRO)

| Signal | Value |
| --- | --- |
| NACP / embedded version string | **1.5.5** (adjacent to “DevilutionX” / “Devilution Team”) |
| Official release asset size | `devilutionx-switch.nro` @ tag **1.5.5** = **20 887 823** bytes (exact match) |
| Linked SDL | **SDL2 2.28.5** (devkitPro Switch port; paths under `.../SDL2-2.28.5/src/video/switch/`) |
| zlib (inflate banner) | 1.3.1 |
| libpng banner fragment | 1.6.48 |
| SHA-256 (local NRO) | `c91e9b97b5c8920ef6c38be6ee93686d7279dfa823e643f7c26a79ec0323e907` |
| Upstream release published | 2025-10-30 (UTC) — tag `1.5.5` |

**Conclusion:** The downloaded homebrew binary is the **official diasurgical DevilutionX 1.5.5 Switch NRO**, redistributed with game MPQs, Russian voice pack, Hellfire MPQs, and an NSP wrapper. It is **not** a custom fork binary for versioning purposes.

---

## 3. Upstream comparison

| Item | Upstream (diasurgical) | Downloaded release |
| --- | --- | --- |
| Engine version | Tag `1.5.5` → commit `7223eeac9e8274fbf665b4de86fda26d3b22c52f` | Same (NRO fingerprint) |
| License (source tree) | `LICENSE.md` Sustainable Use License v1.0 | Shipped root `LICENSE` is Unlicense text (older packaging style); follow **source** `LICENSE.md` for this repo |
| Switch support | First-class: `NINTENDO_SWITCH`, `CMake/platforms/switch.cmake`, `Source/platform/switch/*`, NRO/NACP packaging in root `CMakeLists.txt` | Prebuilt NRO only |
| Switch deps (packages.txt) | `switch-sdl2`, `libnx`, mesa/glad/glm, libpng, libsodium, bzip2, toolchain tools | Satisfied inside official build |
| `master` at audit time | `9c2c9388771be059df9e2ffd4c8fae636cd26199`, `VERSION` = **1.6.0-dev** | N/A |

Upstream Switch platform glue (small, libnx-oriented):

- `docking.cpp` — `appletGetOperationMode` handheld/docked resize  
- `keyboard.cpp` — `swkbd*` software keyboard  
- `romfs.cpp`, `network.cpp`, `random.cpp` (+ asio stubs)  
- CMake forces: no ASAN/UBSAN/tests, vendored SDL_image & libsodium, ZeroTier off, Nintendo gamepad type, `NOEXIT`

---

## 4. Recommended upstream revision for native Switch 2

**Select: tag `1.5.5` / commit `7223eeac9e8274fbf665b4de86fda26d3b22c52f`.**

Reasons:

1. **Binary-proven Switch 1 baseline** — identical to the audited NRO and published `devilutionx-switch.nro`.
2. **Reproducible pin** — release tag beats floating `master` (`1.6.0-dev`) for a porting baseline.
3. **Known Switch CMake path** — `NINTENDO_SWITCH` + `nx_create_nro` already exist; port work is toolchain/API adaptation, not inventing a platform.
4. **SDL2 2.28.5 alignment** — matches Switch 2 sample `sdl2-hello` stock `switch-sdl2` (2.28.5) used with libounce/OunceVK (read-only observation; no claim of a working Diablo NRO on Switch 2).

Defer `master` / 1.6.0-dev until after an initial Switch 2 bring-up; then rebase deliberately.

Git tag in this workspace: **`baseline-upstream`** → that commit.

---

## 5. Reuse vs libounce adaptation

### Reuse as-is (engine / assets pipeline)

- Core game engine, UI, MPQ loading, Lua/mods, translations logic.
- Most of `CMake/Dependencies.cmake` (zlib, bzip2, Lua, sol2, SDL2, SDL_image, SDL_audiolib, libsodium, mpqfs, SheenBidi, etc.).
- Free asset build path (`devilutionx.mpq` / mods) when `smpq` available — **do not** vend proprietary `diabdat.mpq` / Hellfire MPQs.
- Control mapping concepts and `DEVILUTIONX_GAMEPAD_TYPE=Nintendo`.
- Packaging docs under `Packaging/switch/` as reference for SD layout (`/switch/devilutionx`).

### Adapt for Switch 2 / libounce / kaiHEN

| Area | Switch 1 (libnx + switch-sdl2) | Switch 2 expectation |
| --- | --- | --- |
| Runtime | `libnx` (`-lnx`) | **libounce** (libnx-compatible; still `-lnx` via `switch2_rules`) |
| Graphics stack | switch-mesa / EGL as used by stock Switch SDL | **OunceVK** overlay for EGL/GLES (same pattern as sdl2-hello) |
| SDL | stock `switch-sdl2` 2.28.5 | Prefer **same stock** SDL first; **no major SDL backend rewrite** until HW validation |
| Toolchain files | `NINTENDO_SWITCH` / devkitA64 Switch1 rules | ounce-devkit `switch2_rules` / `switch2vars.sh` / isolated Docker |
| Platform code | `#include <switch.h>`, `appletGetOperationMode`, `swkbd*` | Verify API parity under libounce; rewrite only where Switch 2/kaiHEN differs |
| Home menu / exit | `NOEXIT` Switch quirks | Confirm kaiHEN hbmenu memory/launch rules (album vs title override) |
| NSP | Not required for homebrew NRO workflow | Do **not** produce or commit NSP; NRO-only packaging |

### Do not reuse from the download into git

- `diabdat.mpq`, Hellfire MPQs, NSP, prebuilt `devilutionx.nro`, secrets/keys.
- Optional: keep `ru.mpq` / fonts as **runtime user-supplied** assets only.

---

## 6. Acceptance checklist (SD-3)

- [x] Contents listed (NRO/NSP/MPQs/INI/licenses/fonts)
- [x] Version identified (1.5.5)
- [x] Compared to upstream diasurgical/DevilutionX
- [x] Upstream revision recommended (`1.5.5` / `7223eeac…`)
- [x] Reuse vs libounce adaptation documented
- [x] Downloaded release not modified or executed
