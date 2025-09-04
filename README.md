# Drone2 (UE5) — Docker Compose Runner

Run the packaged Unreal Engine game with GPU, audio, and ROS 2 (rclUE) inside Docker.

## Prerequisites
- NVIDIA driver + NVIDIA Container Toolkit (`--gpus all` works; `nvidia-smi` runs on host).
- Linux desktop X11 available (DISPLAY set, e.g., `:0`). On first use: `xhost +local:`.
- Docker and Docker Compose v2.
- Game files present at `~/Unreal/projects/Drone2_packaged` (mapped to `/game`).

## Build
```bash
export UID=$(id -u) GID=$(id -g)
docker compose build
```

## Run
- Interactive shell, then start the game yourself:
```bash
docker compose run --rm drone bash
cd /game/Linux/Drone2/Binaries/Linux
./Drone2
```

- One‑liner to start the game directly:
```bash
export UID=$(id -u) GID=$(id -g)
docker compose run --rm drone bash -lc 'cd /game/Linux/Drone2/Binaries/Linux && ./Drone2'
```

Notes:
- Compose is configured with `network_mode: host` and `ipc: host` for Fast DDS/ROS 2 discovery.
- Container runs as your host user (`UID:GID`) and mounts:
  - X11 socket: `/tmp/.X11-unix`
  - Runtime dir: `/run/user/$UID`
  - Audio: `/dev/snd`
  - Game content: `~/Unreal/projects/Drone2_packaged -> /game`

## Logs
- In‑game logs (host path):
  `~/Unreal/projects/Drone2_packaged/Linux/Drone2/Saved/Logs/`
- Tail while running:
```bash
tail -f ~/Unreal/projects/Drone2_packaged/Linux/Drone2/Saved/Logs/Drone2_2.log
```

## Stopping & Cleanup
- Bring the compose project down:
```bash
docker compose down --remove-orphans
```
- Or stop/remove just the container name used:
```bash
docker stop drone2_packaged && docker rm -f drone2_packaged
```

## ROS 2 (rclUE) Notes
- rclUE uses Fast DDS (`rmw_fastrtps_cpp`). The image installs `libtinyxml2-9` to satisfy Fast DDS.
- With host networking, the game can discover/communicate with host ROS 2 nodes out of the box.
- Optional (explicit RMW): set `RMW_IMPLEMENTATION=rmw_fastrtps_cpp` in `docker-compose.yml` if needed.

## Troubleshooting
- Cannot open window: ensure X11 permission (run `xhost +local:`) and `$DISPLAY` is set.
- No audio: check `/dev/snd` is present on host and mounted.
- ROS 2 errors like `Publish: 300` or `SpinSome: 900/101`: rebuild to ensure dependencies are present:
```bash
docker compose build --no-cache
```
- Headless runs are not supported by this build; an active X11 display is required.

---
Minimal, but covers what you need to build/run and read logs. Adjust the game path mapping in `docker-compose.yml` if your files live elsewhere.
