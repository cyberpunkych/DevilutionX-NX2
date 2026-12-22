# DevilutionX for Nintendo Switch 2

This repository is the Switch 2 port of [DevilutionX](https://github.com/diasurgical/DevilutionX) **1.5.5**, the open-source Diablo engine, built with [ounce-devkit](https://github.com/ouncebrew/ounce-devkit) and [libounce](https://github.com/ouncebrew/libounce).

**You need your own copy of the game.** This repository and the release NRO contain no Diablo or Hellfire MPQ archives, no `diablo.ini` from a purchased install, and no other purchased game files.

DevilutionX is distributed under the Sustainable Use License in [`LICENSE.md`](LICENSE.md). Diablo® is a trademark of Blizzard Entertainment. Game data is copyright Blizzard and is not included. This port is not affiliated with or endorsed by Blizzard.

Upstream README copy: [`README.upstream.md`](README.upstream.md).

## What the release contains

A GitHub release for this port should contain only:

| File | Purpose |
| --- | --- |
| `DevilutionX-Switch2.nro` | Homebrew binary. SHA-256 `43e926ac379a21e0307e49c33fd13adcb53f18633209291edba78c2068e40ef9` (31824143 bytes). Romfs inside the NRO holds DevilutionX free UI assets and translations, not Diablo game data. |
| `SHA256SUMS` | Checksum of that NRO. |
| `README.md` | These instructions. |

Do not attach `diabdat.mpq`, Hellfire MPQs, `spawn.mpq`, a dumped CD/GOG folder, or any other purchased game file.

## Supply your own game files

From a PC copy of **Diablo** (CD or [GOG](https://www.gog.com/game/diablo)), copy at least:

```
diabdat.mpq
```

`DIABDAT.MPQ` on the CD is the same file; the Switch build looks for the lowercase name.

On the Switch 2 SD card, place the NRO and your files at:

```
sdmc:/switch/devilutionx/
  DevilutionX-Switch2.nro
  diabdat.mpq
```

Optional files in the same folder:

| File | Role |
| --- | --- |
| `hellfire.mpq`, `hfmonk.mpq`, `hfmusic.mpq`, `hfvoice.mpq` | Diablo: Hellfire expansion from your own copy |
| `ru.mpq` / `pl.mpq` / `fonts.mpq` | Language packs from [devilutionx-assets](https://github.com/diasurgical/devilutionx-assets) |
| `diablo.ini` | Language and settings |

The NRO already embeds DevilutionX free UI assets in romfs, so `devilutionx.mpq` is not required on the SD card.

Saves are written by the engine under the Switch pref path for `diasurgical` / `devilution`. Keep `sdmc:/switch/devilutionx/` writable.

## Run the NRO on Switch 2

1. Copy `DevilutionX-Switch2.nro` to `sdmc:/switch/devilutionx/`.
2. Copy `diabdat.mpq` from your own Diablo install into that same folder.
3. Add optional Hellfire MPQs, language packs, or `diablo.ini` if you use them.
4. Boot the Switch 2 homebrew environment, hold **R** on a native title to open the homebrew menu, then start `DevilutionX-Switch2.nro`.
5. Do not launch from the album. Album launch leaves too little memory, and the software keyboard will not work.
6. Confirm the file hash before copying:

```sh
sha256sum DevilutionX-Switch2.nro
# 43e926ac379a21e0307e49c33fd13adcb53f18633209291edba78c2068e40ef9
```

Joy-Con controls (same mapping as the Switch 1 DevilutionX port):

| Input | Action |
| --- | --- |
| Left analog or D-Pad | Move hero |
| A | Attack, talk, pick up / place items, OK in menus |
| B | Select spell, back in menus |
| X | Pick up items, open chests and doors, use inventory item |
| Y | Cast spell, delete character in the main menu |
| L | Use health item from belt |
| R | Use mana potion from belt |
| ZL | Character sheet |
| ZR | Inventory |
| Left analog click | Toggle automap |
| Start + Select | Game menu |
| Right analog | Move automap or simulate mouse |
| Touch | Drag to move the pointer; tap to click |

Full control notes, including touch, are in [`docs/manual/platforms/switch.md`](docs/manual/platforms/switch.md).

## Build

You need:

- Git
- Docker
- A local Switch 2 SDK image tagged `ounce-devkit:latest` (this repository does not ship SDK files or credentials)

Clone and build:

```sh
git clone https://github.com/cyberpunkych/DevilutionX-NX2.git
cd DevilutionX-NX2
./scripts/build.sh
./scripts/check-nro.sh dist/DevilutionX-Switch2.nro build-switch2/devilutionx.elf
```

`scripts/build.sh`:

1. Reuses the local `ounce-devkit:latest` Docker image.
2. Cross-compiles with `/opt/devkitpro/libounce/cmake/Switch2.cmake`.
3. Packs DevilutionX free UI assets into the NRO romfs.
4. Writes `dist/DevilutionX-Switch2.nro`.

A rebuild is not expected to match a published NRO SHA-256 byte for byte.

To assemble an SD folder without committing game files:

```sh
ASSETS_SRC=/path/to/your/diablo/files LINK_MODE=copy ./scripts/package.sh
```

`ASSETS_SRC` must contain `diabdat.mpq`. Hellfire and language packs are copied when those filenames are present. The default is NRO-only: `package.sh` does not read a machine-specific download folder.

Do not commit game files. `.gitignore` already rejects `*.mpq`, `*.nsp`, `*.nro`, and `diablo.ini`.

## Source layout

| Path | Role |
| --- | --- |
| `Source/` | DevilutionX engine and game code |
| `CMake/platforms/switch.cmake` | Nintendo Switch platform flags used by the Switch 2 toolchain |
| `scripts/` | Switch 2 NRO build, structural check, and SD packaging |
| `docs/` | Upstream docs plus Switch 2 port notes |
| `Packaging/resources/` | Free DevilutionX UI assets packed into the NRO |

Desktop and other-platform documentation remains in `docs/`. Switch 2 notes are in `docs/DEPENDENCIES.md`, `docs/HARDWARE_TEST.md`, and `docs/KNOWN_ISSUES.md`.
