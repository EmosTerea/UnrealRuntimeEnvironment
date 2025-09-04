# Base image
FROM nvidia/cuda:12.5.0-runtime-ubuntu22.04

# --- packages ---
RUN apt-get update && \
    apt-get install -y --no-install-recommends software-properties-common && \
    add-apt-repository universe && \
    apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      libgl1 libgl1-mesa-glx libglu1-mesa \
      libx11-6 libxrandr2 libxinerama1 libxi6 libxcursor1 libudev1 \
      libfreetype6 libssl3 libpulse0 libsdl2-2.0-0 fonts-dejavu-core \
      libnvidia-gl-575 \
      libvulkan1 libvulkan-dev vulkan-tools \
      libatomic1 libyaml-0-2 libyaml-dev libspdlog1 libspdlog-dev \
      libtinyxml2-9 && \
    rm -rf /var/lib/apt/lists/*

# --- UE plugin symlinks ---
RUN ln -sf /usr/lib/x86_64-linux-gnu/libyaml-0.so.2 /lib64/libyaml.so && \
    ln -sf /usr/lib/x86_64-linux-gnu/libspdlog.so.1 /lib64/libspdlog.so.1

# --- add non‑root user that mirrors host UID/GID ---
ARG UID=1000
ARG GID=1000

# Create supplemental GPU/AV groups first (‑f = no‑error‑if‑exists)
RUN groupadd -r -f audio  && \
    groupadd -r -f video  && \
    groupadd -r -f render && \
    groupadd -g $GID game && \
    useradd  -u $UID -g $GID -m -s /bin/bash game && \
    usermod  -aG audio,video,render game

# Workspace
RUN mkdir -p /game && chown -R game:game /game
USER game
WORKDIR /game
