# Where the source code of an image is

An image contains software under many licenses, some of which (GPL, LGPL and others) entitle you to
the source code. Everything is built from public repositories.

**All projects:** the `.manifest.xml` file next to each image in the releases lists every project
with its address and exact revision. Images from 2026-12-28 on have it; earlier ones listed local
revisions instead.

**Changes:** the patches applied on top are in two places:

- [3Rr0rExE404/treble_patches](https://github.com/3Rr0rExE404/treble_patches), at the revision named
  in the manifest
- [patches/](patches) in this repository, at the commit named in the release

**Parts that are not simply compiled from the manifest:**

| Part | License | Source |
|---|---|---|
| Advanced Privacy | GPL-3.0 | [e/os/advanced-privacy](https://gitlab.e.foundation/e/os/advanced-privacy). Revision and changes are in the `.advanced-privacy.txt` file next to the image |
| BusyBox 1.28.1 (`busybox_phh`) | GPL-2.0 | [busybox-1.28.1.tar.bz2](https://busybox.net/downloads/busybox-1.28.1.tar.bz2). The program comes ready-made from [TrebleDroid/device_phh_treble](https://github.com/TrebleDroid/device_phh_treble) and is not changed here |
| resetprop, from Magisk (`resetprop_phh`) | GPL-3.0 | [TrebleDroid/vendor_magisk](https://github.com/TrebleDroid/vendor_magisk), at the revision named in the manifest |

The kernel and everything on the vendor partition come from Unihertz and are not part of the image.

If something is missing or a link is dead, please open an issue.
