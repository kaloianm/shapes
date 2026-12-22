Gira Pushbutton Sensor Tiles
============================

<img src="../images/gira-pushbutton-sensor-tile.png" width="200">

Replacement cover tiles for Gira Pushbutton Sensor 3 Komfort, with icons engraved into the face.

## Icons

- Up to two per half of the tile: the outer one (nearer the end) for a short press, the inner one for a long press; a single icon always takes the outer spot.
- Each button is a small file in this folder that loads the template and picks its icons from the shared `icons.scad` library, which holds them as SVG path data. [`AGENTS.md`](AGENTS.md) describes how to add one.
- Icons come from [Material Design Icons](https://pictogrammers.com/library/mdi/) (Apache 2.0) or are drawn on the same 24 × 24 grid.

## Printing with OrcaSlicer

### Printer settings

- **Manual filament change:** on, so the printer stops for each color swap and no `T0`/`T1` commands are sent.
- **Change filament G-code:** paste in [`orcaslicer/creality-k1c-change-filament.gcode`](../orcaslicer/creality-k1c-change-filament.gcode). It parks the head at the back-left corner, unloads the filament, pauses for the swap and purges before going back to the print. The stock Creality K1C profile does not pause there.

### Filament settings

- **Filament:** matte or warm white PLA, or ASA/ABS (a closer match to Gira "pure white").
- **Bed temperature:** 60 °C for the first layer, 55 °C after (easier removal).
- **Cooling:** fan off for the first 3 layers (better adhesion).

### Process settings

- **Layer height:** 0.12 mm, first layer 0.2 mm. The icon engraving depth assumes these.
- **Line width:** 0.42 mm, first layer included, with the Arachne wall generator. The finest icon details are 0.5 mm wide.
- **Wall loops:** 3–4. The 1.1–1.5 mm clips then print as solid walls with no infill, which makes them stronger.
- **Top/bottom shells:** 3 bottom shell layers (bottom shell thickness 0), 4 top shell layers with top shell thickness 0 (at 0.6 mm it raises them back to 5). The 1.2 mm floor is then 9 layers: 3 solid, 2 of infill, 4 solid, and the 2 infill layers are the ones printed in the icon color.
- **Elephant foot compensation:** 0.1–0.2 mm (keeps the square face edge crisp).
- **Brim:** mouse ears on the outer contour only (prevents warped corners), ear detection length 2 mm (at 1 mm, OrcaSlicer 2.5.2 can miss the ear on a rounded corner). Check the first layer for ears inside an icon and paint the ears by hand if there are any.
- **Prime tower:** optional, since the purging is done by hand. If kept, make it small (rectangle walls, 35 mm wide, 15 mm³ prime volume, 1 mm brim) and place it next to the tile.

### Icon colors (single extruder)

- Set up two filaments, face and icon, so the preview shows the colors.
- In the preview's layer slider, add a filament change to the icon filament at layer 4 (0.56 mm), the first layer that covers the engraved icons, and back to the face filament at layer 6 (0.80 mm).
- The icons take two layers of the icon color: the first is bridged over the open recess and its lines have gaps between them, which the second fills, so the face color above does not show through.
- Each layer is one color, so these two layers run across the whole tile. Outside the icons they are infill, which shows through the face as a pattern of lines when the sensor's backlight is on; solid layers there would put a grey cast over the whole face instead.
- At each pause, swap the filament, purge until the new color comes out clean, and resume.
- The icon color also shows as a thin line (0.24 mm) around the side edge at that height.
