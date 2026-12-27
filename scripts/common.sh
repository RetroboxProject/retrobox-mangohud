#!/usr/bin/env bash
# shellcheck disable=SC2034  # variables are consumed by the scripts that source this file
# Shared settings of the scripts. Meant to be sourced.

UPSTREAM_URL="https://github.com/flightlessmango/MangoHud.git"

# Where it is installed: a private prefix, so that it never shadows, nor is
# shadowed by, a MangoHud installed by the distribution. It is not in the folder
# of retrobox-core, whose installer replaces it whole.
PREFIX="/opt/retrobox-mangohud"
LIBDIR_REL="lib/mangohud/lib64"

# Absolute path of the repository root.
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd -P)"

# The upstream tag patches/ was made against. Used to 3-way merge the patches
# onto a newer upstream, see fetch.sh.
PATCH_BASE="$(tr -d '[:space:]' < "${REPO_ROOT}/patches/BASE")"

# mh_snapshot SRC: describes the upstream ref of a checkout made by fetch.sh
# and the build being made from it. The date is the one of the build (UTC),
# MH_BUILD_EPOCH (in seconds; default: now), not the one of the upstream commit. Sets:
#   MH_REF       the ref that was asked for (v0.8.4, master, ...)
#   MH_SHA_FULL  its commit
#   MH_STAMP     YYYYMMDD_HHMMSS of the build
#   MH_VERSION   0.8.4.20261029.193000 (a release tag), or 20261029.193000 (anything else)
mh_snapshot() {
    local epoch="${MH_BUILD_EPOCH:-$(date -u +%s)}"
    MH_REF="$(cat "$1/.git/retrobox-ref")"
    MH_SHA_FULL="$(git -C "$1" rev-parse HEAD)"
    MH_STAMP="$(date -u -d "@${epoch}" +%Y%m%d_%H%M%S)"
    MH_VERSION="${MH_STAMP/_/.}"
    [[ ! "${MH_REF}" =~ ^v[0-9]+(\.[0-9]+)*$ ]] || MH_VERSION="${MH_REF#v}.${MH_VERSION}"
}
