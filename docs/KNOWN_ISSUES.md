# Known issues — DevilutionX Switch 2 port

## Host-build

| ID | Issue | Severity | Notes |
| --- | --- | --- | --- |
| HB-1 | `NONET=ON` for the Switch 2 NRO | Low | Multiplayer is off; single-player is the published target |
| HB-2 | Free assets in romfs, not `devilutionx.mpq` | Info | `BUILD_ASSETS_MPQ=OFF`; optional external `devilutionx.mpq` is unused by this packaging |
| HB-3 | Rebuild hashes | Info | A rebuild is not expected to match a published NRO SHA-256 byte for byte |

## Runtime

| ID | Issue | Severity | Notes |
| --- | --- | --- | --- |
| HW-2 | Album launch memory limit | High if ignored | Use title override + R → homebrew menu |
| HW-3 | Software keyboard (`swkbd*`) | Medium | Needs title-override launch, same class as Switch 1 |
| HW-4 | Dock mode resize | Medium | Logic ported from Switch 1 |
| HW-5 | Pref/save path | Medium | Relies on SDL2 `SDL_GetPrefPath` |
| HW-6 | SDL2.pc still references `-L.../libnx` | Low | Switch 2 cmake prefers `portlibs/switch2` for EGL |

## Out of scope

- Proprietary Diablo/Hellfire MPQs in git
- Shipping SDK credentials or the ounce-devkit image
