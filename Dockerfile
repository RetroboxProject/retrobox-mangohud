# The tarball: see build.sh
FROM debian:bookworm AS build
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates git meson ninja-build build-essential binutils pkg-config python3 python3-mako glslang-tools \
    libdbus-1-dev nlohmann-json3-dev libwayland-dev libwayland-egl-backend-dev wayland-protocols libxkbcommon-dev \
    libx11-dev libdrm-dev libgl1-mesa-dev libvulkan-dev libcurl4-openssl-dev libyaml-cpp-dev
WORKDIR /src
COPY . .
ARG MH_REF MH_BUILD_EPOCH
RUN scripts/fetch.sh work/src && scripts/build.sh work/src && scripts/build-tarball.sh work/src /dist

FROM scratch
COPY --from=build /dist /
