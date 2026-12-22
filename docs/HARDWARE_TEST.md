# Hardware test plan — DevilutionX Switch 2

## Artifact under test

| Field | Value |
| --- | --- |
| Path | `dist/DevilutionX-Switch2.nro` |
| Build | `./scripts/build.sh` (ounce-devkit Docker + `Switch2.cmake`) |
| Structural | `./scripts/check-nro.sh` → `NRO0` + `HOMEBREW` + aarch64 ELF |

```sh
sha256sum dist/DevilutionX-Switch2.nro
```

## SD install

1. Copy `DevilutionX-Switch2.nro` to `sdmc:/switch/devilutionx/`.
2. Copy `diabdat.mpq` from your own Diablo install into that folder.
3. Optional: `ru.mpq`, Hellfire MPQs, `diablo.ini`.

## Launch

1. Boot the Switch 2 homebrew environment.
2. Hold **R** on a **native** title to enter the homebrew menu.
3. Do **not** launch from album.
4. Start `DevilutionX-Switch2.nro`.

## Checklist

| # | Test | Expected |
| --- | --- | --- |
| G1 | Boot to main menu | Free assets/romfs + `diabdat.mpq` load; menu visible |
| G2 | Renderer present | Stable frames; no black screen |
| G3 | Dock / undock | Window resize 1280×720 ↔ 1920×1080 |
| I1 | Joy-Con / pad | Move, attack, menus (Nintendo mapping) |
| I2 | Exit / home | Return to the homebrew menu |
| A1 | Music / SFX | Audio from MPQs |
| S1 | New save | Writable pref path; save survives relaunch |
| L1 | Russian | `ru.mpq` / `diablo.ini` language |
| H1 | Hellfire | Optional expansion MPQs |

Record the SHA-256 of the NRO tested and pass/fail per row.
