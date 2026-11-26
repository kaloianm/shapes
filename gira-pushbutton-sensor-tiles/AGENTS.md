# Gira Pushbutton Sensor Tiles

Cover tiles for Gira Pushbutton Sensor 3 Komfort rockers, with icons engraved into the face.

- `gira-pushbutton-sensor-tile-template.scad`: the tile itself and all its dimensions, exposed as the
  `gira_tile()` module. Opened on its own it renders a preview with placeholder rings.
- `svg-path.scad`: reads the `d` attribute of an SVG `<path>` into a 2D shape for the icons.
- `icons.scad`: the shared icon library, one function per icon returning its path data.
- Every other `.scad` file here is one physical button.

## Adding a button

The user says which icons go where, for example "left: mdi:lightbulb short, mdi:lightbulb-group long;
right: mdi:window-shutter-open". You add any missing icons to the library and write the button file.
The user does not paste anything.

### 1. Name

Use the file name the user gives. Names are deliberately ad hoc: never invent one that hints at a
room, a device or the layout of the house. If the user gives no name, ask.

### 2. Icons per side

Each half of the tile (left and right, as seen on the installed face) takes zero, one or two icons,
listed **short press first, long press second**. The template places the short-press icon in the
outer slot (nearer the end) and the long-press icon in the inner one. A single icon always goes in
the outer slot.

### 3. Make sure each icon is in `icons.scad`

An icon named `set:some-name` is the function `set_some_name()` in `icons.scad`. If it is already
there, use it as it is: **never change an existing entry**, since printed buttons depend on it, even
if the icon set has since redrawn the icon. If it is missing, fetch it:

- `mdi:<name>`: `https://raw.githubusercontent.com/Templarian/MaterialDesign-SVG/master/svg/<name>.svg`
- Any other icon: from the URL or file the user gives. For the user's own icon set, the base URL may
  be in your private memory; otherwise ask the user. **Never write that URL or its host name into this
  repository** (files, comments or commit messages); refer to such icons only by their `set:name`.

Check that the SVG has `viewBox="0 0 24 24"`, exactly one `<path>` and no `transform`. If it doesn't,
stop and tell the user rather than converting it. Then add it to `icons.scad` in alphabetical order,
in the same form as the existing entries, with a comment giving its `set:name`. Copy the `d` attribute
verbatim, in full, never shortened or retyped:

```scad
// mdi:lightbulb
function mdi_lightbulb() = "M12,2A7,7 0 0,0 5,9C5,11.38 6.19,13.47 8,14.74V17A1,1 0 0,0 9,18H15A1,1 0 0,0 16,17V14.74C17.81,13.47 19,11.38 19,9A7,7 0 0,0 12,2M9,21A1,1 0 0,0 10,22H14A1,1 0 0,0 15,21V20H9V21Z";
```

Icons are functions, not variables, because `use` imports only functions and modules.

### 4. Write the file

```scad
// <one line on what the button is for, only if the user gave one; same naming rule as the file name>

use <gira-pushbutton-sensor-tile-template.scad>
use <icons.scad>

gira_tile(left = [mdi_lightbulb(), mdi_lightbulb_group()], right = []);
```

- A side with no icons stays plain. Pass `empty_marker = true` only if the user asks for a dot there.
- `use` imports only modules, so a button file cannot change the template's dimensions. Changes to the
  tile itself go into the template and apply to every button.

### 5. Check the render

```bash
openscad --render -o <scratchpad>/<name>.stl <name>.scad
openscad --render --camera=0,0,0,0,180,0,90 --projection=ortho --imgsize=1200,500 \
  -o <scratchpad>/<name>-face.png <name>.scad
```

The second command shows the face as it looks on the wall (left in the image is left on the wall).
Look at the image and confirm that:

- each icon is on the intended side and slot and reads correctly (not mirrored, not upside down)
- no part of an icon is missing or unexpectedly filled; `svg-path.scad` fills overlapping subpaths with
  the even-odd rule, while SVG uses nonzero, so an icon whose subpaths overlap can render differently
  from its source
- no detail is much thinner than one grid unit (0.5 mm), which a 0.4 mm nozzle won't reproduce; mention
  any to the user

Don't compare against OpenSCAD's own `import()` of the SVG: it draws subpaths without a closing `Z` as
outlines instead of filling them (`mdi:power`, for example), where `svg-path.scad` follows the SVG spec.

Show the user the face image. Don't add README rows or preview images for individual buttons.
