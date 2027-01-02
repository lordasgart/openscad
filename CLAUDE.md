# OpenSCAD Project Rules

## Rounding edges

When applying any rounding to an object (minkowski, offset, rotate_extrude, etc.):

1. **Preserve overall dimensions** — the final x, y, z extents must match the original. Compensate by shrinking the inner shape by the rounding radius so the result fills the same bounding box.
2. **Check for gaps** — verify that adjacent objects still share faces without empty space. `minkowski()` with a sphere shifts the object's z-origin by `-r`; always compensate with `translate([0,0,r])` so the bottom stays at z=0 and the top at the intended height.

## Printer

Default printer: Creality K1, build volume 220 x 220 x 250 mm (x, y, z). Parts must fit unless told otherwise.

## STL export

Export STL files to `/home/lordasgart/Nextcloud/Documents/3D/STL/` (named after the .scad file, e.g. `Keil.scad` → `Keil.stl`) unless told otherwise. Do not put STLs in the repo.

OrcaSlicer depends on the machine (check with `flatpak info com.orcaslicer.OrcaSlicer`):

- Flatpak found: start with `flatpak run com.orcaslicer.OrcaSlicer` (config in `~/.var/app/com.orcaslicer.OrcaSlicer/config/OrcaSlicer/`).
- Otherwise (the other machine): AppImage at `~/Portable/OrcaSlicer_Linux_AppImage_Ubuntu2404_V*.AppImage` (use the newest version).
