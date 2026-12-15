FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive FLUTTER_SUPPRESS_ANALYTICS=true CI=true
RUN apt-get update && apt-get install -y --no-install-recommends \
    git ca-certificates curl xz-utils unzip zip clang cmake ninja-build pkg-config \
    libgtk-3-dev libstdc++-12-dev libglu1-mesa libgl1-mesa-dri libgles2 xvfb xauth xdotool \
    imagemagick libcanberra-gtk3-module squashfs-tools desktop-file-utils \
    python3 python3-pip python3-venv python3-setuptools file binutils zstd \
    fonts-dejavu-core dbus-x11 && rm -rf /var/lib/apt/lists/*
ENV PATH="/opt/flutter/bin:${PATH}"
RUN git clone --depth=1 --branch 3.50.2 https://github.com/flutter/flutter.git /opt/flutter && \
    test "$(git -C /opt/flutter rev-parse HEAD)" = 7ba05ddf9b7af365a5d690bd7c42718d74a17a75 && \
    flutter precache --linux && flutter --version
WORKDIR /work
RUN apt-get update && apt-get install -y --no-install-recommends at-spi2-core && rm -rf /var/lib/apt/lists/*
