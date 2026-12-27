# The patches

The build takes MangoHud as it is published and applies the files of `patches/` to it, in the order of their names:

| Patch | From | What it does |
|---|---|---|
| `0001` | Batocera, `003-add-sm8250` | The temperature of the processor in the devices with an SM8250 |
| `0002` | Batocera, `004-Add-Qcom-Bat-Support` | The battery of the ones of Qualcomm |
| `0003` | Batocera, `005-hotkeys` | Only one shortcut, `Shift_R+Undo`, as the others are keys that the games use |
| `0004` | Batocera, `006-no-csv-file` | No summary file when a log ends |
| `0005` | Batocera, `007-msm-gpu-stats` | The use of the graphics of Qualcomm |
| `0006` | Batocera, `008-mali-profiling` | The use of the ones of ARM (Mali) |
| `0007` | Nicolas Adenis-Lamarre | What is needed to load pictures |
| `0008` | Retrobox | The options `image`, `image_max_width` and `background_image` |

Batocera has one more, `001-no-mangohud.json`, that is not needed: this package has a Vulkan layer of its own.

## A new version of MangoHud

`patches/BASE` is the version that they were made for. If one does not fit in a newer one, the build joins the changes of both
(a 3-way merge), so most of the times there is nothing to do. When it cannot, it says which patch and which file.

## Changing them

Apply them to a clean copy of the version of `patches/BASE`, make a commit with the change, and export it:

```bash
git format-patch -1 --full-index --no-signature --zero-commit
```

- One of **Batocera** (`package/batocera/utils/mangohud/`) keeps its author and says where it comes from, `Taken from
  batocera.linux, ...`. It is called `NNNN-batocera-<what>.patch`, and goes before the ones of Retrobox. If it was made for
  another version, apply it with `patch -p1 --fuzz=3`.
- One of **Retrobox** never has changes of Batocera, as its licence is another one.
