#!/usr/bin/env bash
# Build the tarball from a built checkout.
#
#   scripts/build-tarball.sh SRC OUTDIR
#
# It is retrobox-mangohud-<x86_64|aarch64>.tar.gz, with one folder, all of PREFIX:
#   bin/mangohud                       wrapper
#   lib/mangohud/lib64/*.so            libraries
#   share/vulkan/implicit_layer.d/RetroboxMangoHud.<arch>.json
#                                      the Vulkan layer. The loader does not look
#                                      here: only retrobox-core adds it to where it
#                                      does, so no other program sees it
#   share/doc/retrobox-mangohud/{copyright,licenses/,patches/,BUILDINFO}
#   component.ini, install.sh
#
# The difference from a plain `meson install` is that upstream's own
# MangoHud.<arch>.json layer is replaced by one named
# VK_LAYER_RETROBOX_MANGOHUD_overlay_<arch>, switched on by RETROBOX_MANGOHUD=1, so
# it cannot collide with a distro MangoHud.
set -euo pipefail
shopt -s nullglob

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd -P)"
# shellcheck source=scripts/common.sh
. "${HERE}/common.sh"

SRC="${1:?usage: build-tarball.sh SRC OUTDIR}"
OUTDIR="${2:?usage: build-tarball.sh SRC OUTDIR}"
SRC="$(cd "${SRC}" >/dev/null 2>&1 && pwd -P)"
mkdir -p "${OUTDIR}"

fail() { echo "build-tarball.sh: $*" >&2; exit 1; }

# Refuse to publish anything whose licence has not been reviewed.
"${HERE}/check-licenses.sh" "${SRC}"
mh_snapshot "${SRC}"
MACHINE="$(uname -m)"
OUT="${OUTDIR}/retrobox-mangohud-${MACHINE}.tar.gz"

WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT
ROOT="${WORK}/retrobox-mangohud"
DESTDIR="${WORK}/stage" meson install -C "${SRC}/build" --no-rebuild >/dev/null
mv "${WORK}/stage${PREFIX}" "${ROOT}"

# --- sanity: the wrapper must not rely on ld.so's $LIB ------------------------
[[ -x "${ROOT}/bin/mangohud" ]] || fail "no bin/mangohud was installed"
# shellcheck disable=SC2016  # a literal $LIB is what we look for
if grep -q '\$LIB' "${ROOT}/bin/mangohud"; then
    fail "bin/mangohud still contains \$LIB (dynamic_string_tokens not honoured?)"
fi
[[ -f "${ROOT}/${LIBDIR_REL}/libMangoHud.so" ]] || fail "libMangoHud.so not in ${LIBDIR_REL}"

# --- Vulkan layer: Retrobox's own, derived from the one upstream generated ---
LAYER_DIR="${ROOT}/share/vulkan/implicit_layer.d"
upstream_layers=("${LAYER_DIR}"/MangoHud.*.json)
[[ ${#upstream_layers[@]} -gt 0 ]] || fail "upstream generated no Vulkan layer JSON"
for up in "${upstream_layers[@]}"; do
    python3 - "${up}" "${LAYER_DIR}" "${PREFIX}/${LIBDIR_REL}/libMangoHud.so" <<'PYEOF'
import json
import sys
from pathlib import Path

src, layer_dir, expected_lib = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3]
arch = src.stem.removeprefix("MangoHud.")
data = json.loads(src.read_text(encoding="utf-8"))
layer = data["layer"]
layer["name"] = f"VK_LAYER_RETROBOX_MANGOHUD_overlay_{arch}"
layer["enable_environment"] = {"RETROBOX_MANGOHUD": "1"}
layer["disable_environment"] = {"RETROBOX_MANGOHUD_DISABLE": "1"}
# The loader dlopen()s library_path: it must be the absolute path of the private library.
if layer["library_path"] != expected_lib:
    sys.exit(f"build-tarball.sh: library_path is {layer['library_path']!r}, expected {expected_lib!r}")
target = layer_dir / f"RetroboxMangoHud.{arch}.json"
target.write_text(json.dumps(data, indent=4) + "\n", encoding="utf-8")
PYEOF
    rm "${up}"
done

# --- strip --------------------------------------------------------------------
while IFS= read -r -d '' file; do
    if readelf -h "${file}" >/dev/null 2>&1; then
        strip --strip-unneeded "${file}"
    fi
done < <(find "${ROOT}" -type f -print0)

# --- licences -----------------------------------------------------------------
# MIT (and the other licences of upstream and its bundled components) require
# the notices to travel with the binary: `copyright` summarises, licenses/
# carries the verbatim texts and notices.
DOC="${ROOT}/share/doc/retrobox-mangohud"
LIC="${DOC}/licenses"
mkdir -p "${LIC}"

cp "${REPO_ROOT}/packaging/copyright" "${DOC}/copyright"
cp "${REPO_ROOT}"/licenses/*.txt "${LIC}/"
cp "${SRC}/LICENSE" "${LIC}/mangohud.LICENSE"

# Licence files of the subprojects that were built in (versions change, so
# the directory name is stripped of its version).
while IFS= read -r -d '' dir; do
    name="$(basename "${dir}")"
    case "${name}" in packagecache|packagefiles) continue ;; esac
    base="$(sed -E 's/-[0-9][0-9.]*$//' <<<"${name}")"
    while IFS= read -r -d '' file; do
        cp "${file}" "${LIC}/${base}.$(basename "${file}")"
    done < <(find "${dir}" -maxdepth 1 -type f \( -iname 'LICEN[CS]E*' -o -iname 'COPYING*' \) -print0)
    for file in "${dir}"/LICENSES/*; do
        cp "${file}" "${LIC}/${base}.LICENSES.$(basename "${file}")"
    done
done < <(find "${SRC}/subprojects" -mindepth 1 -maxdepth 1 -type d -print0)

# Notices that live inside vendored headers: copy the comment block verbatim.
extract() { # extract OUT SRCFILE AWK_PROGRAM
    awk "$3" "${SRC}/$2" > "${LIC}/$1"
    [[ -s "${LIC}/$1" ]] || fail "could not extract the notice for $1 from $2"
}
extract elfhacks.NOTICE       include/elfhacks.h          '/\/\* elfhacks.h --/{f=1} f{print} f&&/\*\//{exit}'
extract nvml.NOTICE           include/nvml.h              'f==0&&/\/\*/{f=1} f{print} f&&/\*\//{exit}'
extract khrplatform.NOTICE    include/KHR/khrplatform.h   'f==0&&/\/\*/{f=1} f{print} f&&/\*\//{exit}'
extract ghc-filesystem.NOTICE include/filesystem.h        '/^\/\//{print; next} {exit}'
# stb_*.h are added by the Retrobox patches: dual licensed (MIT or public
# domain), the licence text is at the end of each header.
for stb in stb_image stb_image_resize2; do
    if [[ -f "${SRC}/src/${stb}.h" ]]; then
        extract "${stb}.NOTICE" "src/${stb}.h" '/This software is available under 2 licenses/{f=1} f&&/^\*\//{exit} f{print}'
    fi
done

# --- patches and build information --------------------------------------------
cp -R "${REPO_ROOT}/patches" "${DOC}/"
cat > "${DOC}/BUILDINFO" <<EOF2
upstream: ${UPSTREAM_URL}
ref:      ${MH_REF}
commit:   ${MH_SHA_FULL}
built:    ${MH_STAMP} (UTC)
patches:  made against ${PATCH_BASE}
EOF2

# --- what makes it a component, and its installer -----------------------------
for file in component.ini install.sh; do
    sed -e "s|@PREFIX@|${PREFIX}|g" -e "s|@MACHINE@|${MACHINE}|g" -e "s|@ARCH@|$(dpkg --print-architecture)|g" \
        -e "s|@VERSION@|${MH_VERSION}|g" "${REPO_ROOT}/packaging/${file}" > "${ROOT}/${file}"
done
chmod -R u=rwX,go=rX "${ROOT}"
chmod 755 "${ROOT}/install.sh"

tar -C "${WORK}" --owner=0 --group=0 --numeric-owner -czf "${OUT}" retrobox-mangohud
echo "build-tarball.sh: built ${OUT}"
