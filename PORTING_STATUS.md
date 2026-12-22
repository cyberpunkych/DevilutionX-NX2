# Porting status — DevilutionX Switch 2

| Item | Status |
| --- | --- |
| Upstream | DevilutionX 1.5.5 (`7223eeac9e8274fbf665b4de86fda26d3b22c52f`) |
| Switch 2 NRO build | `./scripts/build.sh` |
| Structural NRO check | `./scripts/check-nro.sh` |
| Game data | User-supplied; never stored in git |
| On-device result | Hardware run reported as working after the first NRO |

## Verification

| Check | Result |
| --- | --- |
| Source pin vs DevilutionX 1.5.5 | Pass |
| No diabdat / NSP / NRO blobs in git | Pass |
| Cross-compile + link with libounce | Pass |
| Structural NRO (`HOMEBREW` / `NRO0`, aarch64) | Pass |
| Users supply their own MPQs | Documented in `README.md` |
