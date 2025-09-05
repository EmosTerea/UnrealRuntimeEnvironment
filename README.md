# Drone2 (UE5) — Docker Compose Runner

Run the packaged Unreal Engine game with GPU, audio, and ROS 2 (rclUE) inside Docker.

## Prerequisites
- NVIDIA driver + NVIDIA Container Toolkit (`--gpus all` works; `nvidia-smi` runs on host).
  The image does not install a specific NVIDIA driver; it relies on the host
  driver mounted at runtime by the NVIDIA Container Toolkit. This keeps the
  image portable across machines and avoids driver/library mismatches.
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
- GPU capabilities kept minimal: `graphics,utility,display,video` (no CUDA compute by default).
 - Vulkan/EGL JSONs mounted from host: we bind-mount `/usr/share/vulkan/icd.d`
   and `/usr/share/glvnd/egl_vendor.d` to ensure the Vulkan and EGL loaders
   discover the NVIDIA driver properly across distros/toolkit versions.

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
- Explicit RMW is already set in compose; you can override per-invocation via env.

## Troubleshooting
- Cannot open window: ensure X11 permission (run `xhost +local:`) and `$DISPLAY` is set.
- No audio: check `/dev/snd` is present on host and mounted.
- ROS 2 errors like `Publish: 300` or `SpinSome: 900/101`: rebuild to ensure dependencies are present:
```bash
docker compose build --no-cache
```
- Headless runs are not supported by this build; an active X11 display is required.
 - `vulkaninfo` fails with `ERROR_INCOMPATIBLE_DRIVER`: confirm the two JSON
   mounts exist in `docker-compose.yml` under the `volumes:` section:
   - `/usr/share/vulkan/icd.d:/usr/share/vulkan/icd.d:ro`
   - `/usr/share/glvnd/egl_vendor.d:/usr/share/glvnd/egl_vendor.d:ro`
   These let the loader find `nvidia_icd.json` and `10_nvidia.json` from the host.

### NVIDIA driver handling (important)
- We do NOT install `libnvidia-*` packages inside the container. The NVIDIA
  Container Toolkit mounts the host's driver libraries at runtime, which is the
  recommended approach for portability and to avoid version skew.
- If you need to enforce a minimum driver/toolkit requirement, add a constraint
  in `docker-compose.yml`, for example:
  - `NVIDIA_REQUIRE_CUDA: "cuda>=12.5 driver>=525"`
  The official CUDA base images already set `NVIDIA_REQUIRE_CUDA` for the CUDA
  version they contain; adding `driver>=...` is optional and will fail fast on
  older host drivers.

### When to use a CUDA base image
If you later need CUDA user-space libraries (e.g., running CUDA kernels or
DL frameworks inside this container), switch the base image in `Dockerfile` to
`nvidia/cuda:<version>-runtime-ubuntu22.04` and re-enable the
`compute` capability in compose. For UE runtime-only graphics, the current
Ubuntu base + host-mounted drivers is preferred (smaller and more portable).


---
Minimal, but covers what you need to build/run and read logs. Adjust the game path mapping in `docker-compose.yml` if your files live elsewhere.
