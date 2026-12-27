# The licences

What the packages have inside, and what to look at before adding anything. The full texts are in `licenses/`, and the packages
install all of them.

- **MangoHud** is MIT, and so is the patch of Retrobox (`0008`), which derives from it.
- **The patches of Batocera** (`0001` to `0006`) are LGPL-3.0-or-later. Their terms are met because the patches are here and the
  libraries can be replaced.
- **The patch `0007`** does not say its licence; it is treated as MIT, as MangoHud. It brings `stb_image` and
  `stb_image_resize2`, which are MIT or public domain.
- **What MangoHud has inside** (imgui, implot, spdlog, the Vulkan headers, the Fork Awesome font...) is in
  `packaging/copyright`, one by one. MangoHud does not say where the fonts of `src/font_default.h` and `src/font_unispace.c` come
  from.

Do not add code with a licence that is not compatible: it would affect the whole library.

## When the build stops for a licence

`scripts/check-licenses.sh` fails if a new MangoHud brings something that nobody has looked at yet. Read its licence, describe it
in `packaging/copyright`, and add it to `packaging/licenses-reviewed.txt`. `ALLOW_UNREVIEWED_LICENSES=1` makes it only a warning,
to try a build.
