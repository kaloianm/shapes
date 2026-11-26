Shapes for 3D printing (OpenSCAD)
=================================

This repository contains parametric shapes modeled in OpenSCAD, intended to be exported as STL files and printed on a 3D printer.

## Models

| | Model | File |
| --- | --- | --- |
| <img src="images/gira-pushbutton-sensor-tile.png" width="100"> | **Gira Pushbutton Sensor Tiles**<br>Replacement cover tiles for Gira Pushbutton Sensor 3 Komfort, with icons engraved into the face<br><br>*Icons:*<br>• Up to two per half of the tile: the outer one (nearer the end) for a short press, the inner one for a long press; a single icon always takes the outer spot<br>• Each button is a small file in the folder that loads the template and picks its icons from the shared `icons.scad` library, which holds them as SVG path data; [`AGENTS.md`](gira-pushbutton-sensor-tiles/AGENTS.md) there describes how to add one<br>• Icons from [Material Design Icons](https://pictogrammers.com/library/mdi/) (Apache 2.0) or drawn on the same 24 × 24 grid<br><br>*Print settings:*<br>• Filament: matte or warm white PLA, or ASA/ABS (closer match to Gira "pure white")<br>• Layer height: 0.12 mm, first layer 0.2 mm (the icon engraving depth assumes these)<br>• Brim: mouse ear (prevents warped corners)<br>• Bed: 60 °C first layer, 55 °C after (easier removal)<br>• Fan: off for the first 3 layers (better adhesion)<br>• Wall loops: 3–4 (the 1.1–1.5 mm clips then print as solid walls with no infill, which makes them stronger)<br>• Elephant foot compensation: 0.1–0.2 mm (keeps the square face edge crisp)<br><br>*Icon colors (single extruder):*<br>• Add a color change to the icon filament at layer 4 (0.56 mm in the layer slider), the first layer that covers the engraved icons<br>• Add a color change back to the face filament at layer 5 (0.68 mm)<br>• The icon color also shows as a thin line around the side edge at that height | [`gira-pushbutton-sensor-tiles/`](gira-pushbutton-sensor-tiles/) |
| <img src="images/shelly-switch.png" width="100"> | **Shelly Switch Adapter**<br>Adapter enclosure for fitting a Shelly Mini behind a wall switch | [`shelly-switch.scad`](shelly-switch.scad) |

## Usage

- Open any of the `.scad` files in OpenSCAD.
- Adjust parameters at the top of the file as needed.
- Press F6 (Render) to generate the final model.
- Export the model as an STL file and slice/print it with your preferred toolchain.
