#!/usr/bin/env bash
# Build the tarball from a built checkout, for any distribution.
#
#   scripts/build-tarball.sh SRC OUTDIR
#
# It is retrobox-mangohud-<x86_64|aarch64>.tar.gz, with one folder: all of PREFIX, which has
# to be the one it was built with, and install.sh. The Vulkan layer goes in PREFIX too: only
# retrobox-core adds it to where the loader looks, so no other program sees it.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd -P)"
# shellcheck source=scripts/common.sh
. "${HERE}/common.sh"

SRC="${1:?usage: build-tarball.sh SRC OUTDIR}"
OUTDIR="${2:?usage: build-tarball.sh SRC OUTDIR}"
SRC="$(cd "${SRC}" >/dev/null 2>&1 && pwd -P)"
mkdir -p "${OUTDIR}"

mh_snapshot "${SRC}"
MACHINE="$(uname -m)"

WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT
"${HERE}/stage.sh" "${SRC}" "${WORK}/stage"
ROOT="${WORK}/${PKG_NAME}"
mv "${WORK}/stage${PREFIX}" "${ROOT}"
mkdir -p "${ROOT}/share/doc"
mv "${WORK}/stage/usr/share/vulkan" "${ROOT}/share/"
mv "${WORK}/stage/usr/share/doc/${PKG_NAME}" "${ROOT}/share/doc/"

for file in component.ini install.sh; do
    sed -e "s|@PREFIX@|${PREFIX}|g" -e "s|@MACHINE@|${MACHINE}|g" -e "s|@ARCH@|$(dpkg --print-architecture)|g" \
        -e "s|@VERSION@|${MH_DEB_VERSION}${MH_REV_DATE}|g" "${REPO_ROOT}/packaging/${file}" > "${ROOT}/${file}"
done
chmod 755 "${ROOT}/install.sh"

OUT="${OUTDIR}/${PKG_NAME}-${MACHINE}.tar.gz"
tar -C "${WORK}" --owner=0 --group=0 --numeric-owner -czf "${OUT}" "${PKG_NAME}"
echo "build-tarball.sh: built ${OUT}"
