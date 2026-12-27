#!/usr/bin/env bash
# Install the tarball in a CLEAN container of Debian, with the only libraries that any
# desktop has, and check it.
#
#   tests/smoke.sh TARBALL
set -euo pipefail

TARBALL="$(realpath "${1:?usage: smoke.sh TARBALL}")"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

fail() { echo "smoke.sh: FAIL: $*" >&2; exit 1; }

PREFIX=/opt/retrobox-mangohud
LAYER_DIR="${PREFIX}/share/vulkan/implicit_layer.d"
DOC="${PREFIX}/share/doc/retrobox-mangohud"
COMPONENT=/usr/local/share/retrobox/components/mangohud

[[ "${TARBALL}" == */retrobox-mangohud-"$(uname -m)".tar.gz ]] || fail "the file name does not end in -$(uname -m).tar.gz"
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    binutils libwayland-client0 libx11-6 libxkbcommon0
tar -xzf "${TARBALL}" -C "${WORK}"
# (twice: the second one is an update)
"${WORK}/retrobox-mangohud/install.sh"
"${WORK}/retrobox-mangohud/install.sh"
grep -qx 'version = [0-9.]*' "${COMPONENT}/component.ini" || fail "component.ini has no version"

LIBDIR="${PREFIX}/lib/mangohud/lib64"

[[ -x "${PREFIX}/bin/mangohud" ]]   || fail "${PREFIX}/bin/mangohud missing or not executable"
[[ -f "${LIBDIR}/libMangoHud.so" ]] || fail "libMangoHud.so missing from ${LIBDIR}"

# The wrapper must have the absolute libdir baked in, not ld.so's $LIB.
# shellcheck disable=SC2016  # a literal $LIB is what we look for
if grep -q '\$LIB' "${PREFIX}/bin/mangohud"; then
    fail "wrapper still uses \$LIB"
fi
# (the wrapper preloads libMangoHud_shim.so in recent releases, libMangoHud.so
# in older ones: accept any libMangoHud*.so from the private libdir)
if ! "${PREFIX}/bin/mangohud" env | grep -qE "^LD_PRELOAD=.*${LIBDIR}/libMangoHud[A-Za-z_]*\.so"; then
    "${PREFIX}/bin/mangohud" env | grep -E 'LD_PRELOAD|LD_LIBRARY_PATH' >&2 || true
    fail "wrapper does not preload a library from ${LIBDIR}"
fi

# Licence notices must travel with the binary.
for f in copyright BUILDINFO licenses/MIT.txt licenses/mangohud.LICENSE licenses/imgui.LICENSE.txt \
         licenses/spdlog.LICENSE licenses/Apache-2.0.txt licenses/elfhacks.NOTICE licenses/nvml.NOTICE \
         licenses/stb_image.NOTICE licenses/stb_image_resize2.NOTICE licenses/LGPL-3.0.txt; do
    [[ -s "${DOC}/${f}" ]] || fail "${DOC}/${f} is missing"
done

# Exactly one Retrobox Vulkan layer, enabled by RETROBOX_MANGOHUD.
layers=("${LAYER_DIR}"/RetroboxMangoHud.*.json)
[[ ${#layers[@]} -eq 1 && -f "${layers[0]}" ]] || fail "expected one RetroboxMangoHud.*.json in ${LAYER_DIR}, found ${#layers[@]}"
layer="${layers[0]}"
grep -q '"VK_LAYER_RETROBOX_MANGOHUD_overlay_' "${layer}" || fail "layer name is not the Retrobox one"
grep -q '"RETROBOX_MANGOHUD": "1"' "${layer}" || fail "layer is not enabled by RETROBOX_MANGOHUD=1"
grep -q '"RETROBOX_MANGOHUD_DISABLE": "1"' "${layer}" || fail "layer has no RETROBOX_MANGOHUD_DISABLE"
lib_in_json="$(sed -n 's/.*"library_path": *"\([^"]*\)".*/\1/p' "${layer}")"
[[ -f "${lib_in_json}" ]] || fail "library_path ${lib_in_json} does not exist"

# Nothing in it may need python at run time (the target system is not
# guaranteed to have it, and `#!/usr/bin/env python` is not valid on Debian,
# Ubuntu or Fedora without extra packages). Python is a build-time tool only.
py="$(grep -rIlE '^#![[:space:]]*[^[:space:]]*(/|[[:space:]])python' "${PREFIX}" || true)"
[[ -z "${py}" ]] || fail "scripts that need python:
${py}"

# Every ELF file must resolve all its shared libraries in a clean system.
while IFS= read -r -d '' file; do
    if readelf -h "${file}" >/dev/null 2>&1 && ldd "${file}" 2>/dev/null | grep -q 'not found'; then
        ldd "${file}" | grep 'not found' >&2
        fail "unresolved shared libraries in ${file}"
    fi
done < <(find "${PREFIX}" -type f -print0)

"${PREFIX}/install.sh" --uninstall
[[ ! -e "${PREFIX}" && ! -L "${COMPONENT}" ]] || fail "--uninstall left something"

echo "smoke.sh: OK (${TARBALL##*/})"
