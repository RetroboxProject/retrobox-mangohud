# Building it

```bash
sudo scripts/install-build-deps.sh                  # in Debian, Ubuntu or Fedora
scripts/fetch.sh work/src                           # MangoHud with the patches (--ref: a tag, branch or commit)
scripts/build.sh work/src
PKG_REVISION=1 scripts/build-deb.sh work/src dist   # or build-rpm.sh
```

`MICROARCH=v3` makes it for the newer PC processors (x86-64-v3) only. It has to be in the last two commands.

## In GitHub

The workflow *build* makes the packages for the latest Debian, the two latest Ubuntu LTS and the two latest Fedora, tries each
one in a clean system and publishes them. It looks for the distributions by itself (`scripts/resolve-matrix.py`), so there is
nothing to change when a new one comes out. It runs:

- every two months, if there is a new MangoHud. If it fails, it opens an issue;
- when the patches or the packages change;
- by hand, for any version of MangoHud.

Retrobox's [repository](https://github.com/RetroboxProject/apt) takes the packages from there.

## The version of the packages

`0.8.4-12.20260527.140811~ubuntu24.04` is MangoHud 0.8.4, the 12th run of the workflow, when it was built (UTC) and for which
distribution. The package has the exact commit in `/usr/share/doc/retrobox-mangohud/BUILDINFO`.

## What is installed

| | |
|---|---|
| `/opt/retrobox/libexec/mangohud/` | The program and its libraries, where no other program looks for them |
| `/usr/share/vulkan/implicit_layer.d/RetroboxMangoHud.<arch>.json` | The Vulkan layer, which has to be there. It is only used with `RETROBOX_MANGOHUD=1` |
| `/usr/lib/environment.d/64-retrobox-mangohud.conf` | Keeps that layer off outside Retrobox |
