# Base image: match packaging environment (Ubuntu 24.04)
FROM ubuntu:24.04

# --- packages ---
RUN apt-get update && \
    apt-get install -y --no-install-recommends software-properties-common && \
    add-apt-repository universe && \
    apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      # Graphics/Vulkan: use GLVND loaders; rely on host NVIDIA driver via Container Toolkit
      libglvnd0 libgl1 libglx0 libegl1 libglu1-mesa \
      mesa-utils \
      libx11-6 libxrandr2 libxinerama1 libxi6 libxcursor1 libudev1 \
      libfreetype6 libssl3 libpulse0 libsdl2-2.0-0 fonts-dejavu-core \
      libvulkan1 vulkan-tools \
      libatomic1 libyaml-0-2 libspdlog1.12 \
      libtinyxml2-10 libfmt9 liblttng-ust1t64 && \
    rm -rf /var/lib/apt/lists/*

# NOTE: Do not install a specific NVIDIA driver inside the image.
# The NVIDIA Container Toolkit mounts the host's driver stack at runtime.

# --- UE plugin symlinks ---
# Provide unversioned names in standard lib dir so rclUE plugins resolve
RUN ln -sf /usr/lib/x86_64-linux-gnu/libyaml-0.so.2 /usr/lib/x86_64-linux-gnu/libyaml.so && \
    ln -sf /usr/lib/x86_64-linux-gnu/libspdlog.so.1 /usr/lib/x86_64-linux-gnu/libspdlog.so && \
    ln -sf /usr/lib/x86_64-linux-gnu/libfmt.so.9 /usr/lib/x86_64-linux-gnu/libfmt.so

# --- add non‑root user that mirrors host UID/GID ---
ARG UID=1000
ARG GID=1000

# Create supplemental GPU/AV groups first (‑f = no‑error‑if‑exists)
RUN groupadd -r -f audio  && \
    groupadd -r -f video  && \
    groupadd -r -f render && \
    groupadd -g $GID -o game && \
    useradd  -u $UID -o -g $GID -m -s /bin/bash game && \
    usermod  -aG audio,video,render game

# Workspace
RUN mkdir -p /game && chown -R game:game /game
USER game
WORKDIR /game
