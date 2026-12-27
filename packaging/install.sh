#!/usr/bin/env bash
# Installs retrobox-mangohud for all the users, over the version that there is.
#
#   sudo ./install.sh
#   sudo @PREFIX@/install.sh --uninstall
set -euo pipefail

PREFIX="@PREFIX@"
# Where retrobox-core looks for it. There is nothing else out of PREFIX.
COMPONENT="/usr/local/share/retrobox/components/mangohud"

die() { echo "install.sh: $*" >&2; exit 1; }

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd -P)"
[[ $# -eq 0 || "$*" == --uninstall ]] || die "the only option is --uninstall"
[[ "${EUID}" -eq 0 ]] || die "it needs root: use sudo"

if [[ $# -eq 1 ]]; then
    rm -rf "${PREFIX}" "${COMPONENT}"
    echo "retrobox-mangohud is removed"
    exit
fi

[[ "$(uname -m)" == "@MACHINE@" ]] || die "this one is for @MACHINE@, not for $(uname -m)"
[[ "${here}" != "${PREFIX}" ]] || die "this one is installed already: to update it, run the one of the new tarball"
mkdir -p "$(dirname "${PREFIX}")" "$(dirname "${COMPONENT}")"
rm -rf "${PREFIX}.new"
cp -R "${here}" "${PREFIX}.new"
chmod -R u=rwX,go=rX "${PREFIX}.new"
rm -rf "${PREFIX}"
mv "${PREFIX}.new" "${PREFIX}"
ln -sfn "${PREFIX}" "${COMPONENT}"
echo "retrobox-mangohud is installed in ${PREFIX}"
