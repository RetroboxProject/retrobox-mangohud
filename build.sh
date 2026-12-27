#!/usr/bin/env bash
# Builds the tarball in a container of Debian 12, with Docker, and leaves it in dist/.
#
#   ./build.sh [amd64|arm64]        (default: for this machine)
#
# MH_REF          the version of MangoHud: a tag, branch or commit (default: the one of patches/BASE)
# MH_BUILD_EPOCH  its date, in seconds (default: now)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

arch="${1:-$(docker version --format '{{.Server.Arch}}')}"
docker buildx build --platform "linux/${arch}" --build-arg MH_REF \
    --build-arg "MH_BUILD_EPOCH=${MH_BUILD_EPOCH:-$(date -u +%s)}" --output dist .
echo "build.sh: the tarball is in dist/"
