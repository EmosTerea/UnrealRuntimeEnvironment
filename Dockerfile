# FROM nvidia/cuda:12.5.0-runtime-ubuntu22.04
ARG BASE_IMAGE=ubuntu:22.04
FROM ${BASE_IMAGE}

# --- packages (your section unchanged) ---
RUN apt-get update && \
    apt-get install -y --no-install-recommends software-properties-common && \
    add-apt-repository universe && \
    apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      libgl1 libgl1-mesa-glx libglu1-mesa \
      libx11-6 libxrandr2 libxinerama1 libxi6 libxcursor1 libudev1 \
      libfreetype6 libssl3 libpulse0 libsdl2-2.0-0 fonts-dejavu-core \
      libatomic1 libyaml-0-2 libyaml-dev libspdlog1 libspdlog-dev \
      mesa-vulkan-drivers libvulkan1 vulkan-tools mesa-utils libdrm2 \
      va-driver-all vainfo vdpauinfo ocl-icd-libopencl1 && \
    rm -rf /var/lib/apt/lists/*

# --- UE plugin symlinks (your section unchanged) ---
RUN ln -sf /usr/lib/x86_64-linux-gnu/libyaml-0.so.2 /lib64/libyaml.so && \
    ln -sf /usr/lib/x86_64-linux-gnu/libspdlog.so.1 /lib64/libspdlog.so.1

# --- add non‑root user that mirrors host UID/GID ---
ARG UID=1000
ARG GID=1000
RUN groupadd -g $GID game && \
    useradd -u $UID -g $GID -m -s /bin/bash game && \
    getent group audio  >/dev/null || groupadd -r audio && \
    getent group video  >/dev/null || groupadd -r video && \
    getent group render >/dev/null || groupadd -r render && \
    usermod -aG audio,video,render game

# give the user write access to the game folder
RUN mkdir -p /game && chown -R game:game /game

# test commit

USER game
WORKDIR /game
