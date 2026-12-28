# Kasm ET: Legacy
ET: Legacy (https://www.etlegacy.com) is an open-source, up-to-date client for Wolfenstein: Enemy Territory, the free team-based multiplayer shooter. Packaged for Kasm Workspaces (https://kasmweb.com)

The original game data is not in the image because its license does not allow bundling it. On first start you are shown the license, and the data (230 MB) is downloaded from the ET: Legacy mirror and checked. Use a persistent profile to keep it.

Mouse aiming needs pointer lock: set the `KVNC_POINTER_GAME_MODE=true` environment variable, which the registry entry already does, or turn on Game Cursor Mode in the Kasm control panel. A GPU is recommended.

Load this image into Kasm Workspaces by adding the Sully's Choice Kasm Workspace Registry: https://sullyschoice.github.io/kasm-registry/

## Tags
- `latest`, `1.19.0-rolling` - Kasm Workspaces 1.19 and older
- `1.20.0-rolling` - Kasm Workspaces 1.20 and newer

## Manual Run

```bash
sudo docker run --rm -it --shm-size=512m -p 6901:6901 -e VNC_PW=password -e KVNC_POINTER_GAME_MODE=true sccr.sullyschoice.net/sullyschoice/kasm-et-legacy:latest
```

Access via your browser: `https://<your ip>:6901` username: `kasm` , password: `password`

## Build
```bash
sudo docker build -t et-legacy:latest -f Dockerfile .
# Kasm 1.20 variant
sudo docker build --build-arg BASE_TAG=develop -t et-legacy:1.20.0-rolling -f Dockerfile .
```
