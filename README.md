# retrobox-mangohud

[MangoHud](https://github.com/flightlessmango/MangoHud) shows information, like the frames per second, over a game. This is
the same program with one more thing: it can draw a **picture around the game**.

[Retrobox](https://github.com/RetroboxProject/retrobox-core) uses it for the bezels, the frames that fill the sides of the
screen in the old games, in the emulators that cannot draw them. RetroArch does not need it.

## Install

Retrobox's installer brings it. On its own, in any distribution, for PC and ARM (the same line updates it):

```bash
curl -fsSL "https://github.com/RetroboxProject/retrobox-mangohud/releases/latest/download/retrobox-mangohud-$(uname -m).tar.gz" |
    tar -xz && sudo retrobox-mangohud/install.sh
sudo /opt/retrobox-mangohud/install.sh --uninstall      # to remove it
```

There is nothing to set up. Retrobox uses it by itself, and it does not touch the MangoHud of your system: they can both be
installed.

## Using it without Retrobox

It has these options more than MangoHud, for the games of OpenGL and Vulkan:

| | |
|---|---|
| `background_image` | A picture that fills the screen, over the game. Its middle has to be transparent |
| `image` | A picture inside the panel |
| `image_max_width` | Its width |

```bash
RETROBOX_MANGOHUD=1 XDG_DATA_DIRS="/opt/retrobox-mangohud/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}" \
    MANGOHUD_CONFIG="background_image=$PWD/bezel.png" /opt/retrobox-mangohud/bin/mangohud ./game
```

(The first line is for Vulkan, where its layer is off outside Retrobox so that it does not mix with your MangoHud.)

It is only for 64-bit games. Its shortcut to show and hide the panel is
<kbd>Right Shift</kbd> + <kbd>Undo</kbd>.

## Documentation

- [The patches](docs/patches.md): what they change, and what to do with a new version of MangoHud
- [Building it](docs/building.md): by hand, in GitHub, and what is installed
- [The licences](docs/licenses.md) of all that is inside

## License

What is in this repository is MIT (see [LICENSE](LICENSE)), except the patches of Batocera, which are LGPL-3.0-or-later.
