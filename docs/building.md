# Building it

```bash
./build.sh        # the tarball for this computer, in dist/; or ./build.sh arm64
```

It needs nothing but Docker, as it is made in a container of Debian 12 ([`Dockerfile`](../Dockerfile)). `MH_REF` is another
version of MangoHud: a tag, branch or commit.

## In GitHub

The workflow *build* makes the tarballs with `build.sh`, for PC and ARM, tries them in a clean system and publishes them. It
runs:

- every two months, if there is a new MangoHud. If it fails, it opens an issue;
- when the patches or the scripts change;
- by hand, for any version of MangoHud.

The version, `0.8.4.20260527.140811`, is the one of MangoHud and when it was built (UTC). `share/doc/retrobox-mangohud/BUILDINFO`
has the exact commit.

## What is installed

All of it is in `/opt/retrobox-mangohud`, where no other program looks for it: the program, its libraries, its licences and its
Vulkan layer, which is only used with `RETROBOX_MANGOHUD=1`. Out of there is only a link to it,
`/usr/local/share/retrobox/components/mangohud`, where Retrobox looks for its components.
