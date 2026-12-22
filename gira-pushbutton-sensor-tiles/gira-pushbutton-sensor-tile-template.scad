// Template for replacement/customizable cover tiles of a Gira Pushbutton Sensor.
//
// A shallow tray with a raised lip and a retaining arch clip on each short end, plus two small pins
// inside the tray, and icons engraved into the face. Intended to fit the Gira Pushbutton Sensor 3
// Komfort family, including the 3-gang KNX variant documented by Gira as item no. 5133 00.
//
// Product reference: https://katalog.gira.de/en-INT/datenblatt/4010337086857
//
// Each physical button gets its own small file in this directory that loads this template with
// `use <gira-pushbutton-sensor-tile-template.scad>` and calls gira_tile() with its icons from
// icons.scad (AGENTS.md here describes how). Opening this file on its own renders a preview with placeholder icons.
//
// Print with the flat face on the bed (clips pointing up); no supports are needed.

use <svg-path.scad>
use <icons.scad>

// Smooth edge rounding
tile_fn = 50;

// Small epsilon to avoid SCAD Z-fighting (explained at https://en.wikipedia.org/wiki/Z-fighting)
eps = 0.01;

///////////////////////////////////////////////////////////////////////////////////////////////////
// Configuration Block

// Outer envelope of the tile:
// The flat face at z = 0 is the visible side.
length = 55.5; // mm
width = 18.5; // mm
thickness = 1.7; // mm

// Cosmetics of the visible face:
// Rounded plan-view corners and a straight (square) face edge. The face is the first layer, so enable
// elephant's foot compensation in the slicer to keep that edge crisp. Set to 0 for square corners.
corner_radius = 1; // mm

// Shell:
// The tray cavity is whatever is left inside the perimeter wall above the floor.
wall_thickness = 1; // mm
floor_thickness = 1.2; // mm (the original tile is 1 mm; 1.2 mm is a bit stiffer while keeping the tile slim)

// Raised lip across each short end, on top of the rim, that the clip stands on.
lip_height = 0.5; // mm

// Retaining arch clip on each short end:
// Two legs and a top bar. Only the two outer top corners are rounded. The clip is flush with the
// outer end face and grows inward only; the lip under it and the end of the tray cavity are filled
// to the same thickness so the clip is fully supported down to the floor.
clip_thickness = 1.5; // mm (the original tile is 1 mm; 1.5 mm makes the legs stronger when printed using PLA and still fits the slot)
clip_width = 16; // mm (the original tile is 15 mm; 16 mm sits snugly in the guide instead of moving around)
clip_height = 4.8; // mm
clip_bar_height = 2; // mm
clip_gap = 8; // mm, between the legs
clip_corner_radius = 0.5; // mm
// 45-degree chamfers in the two top corners of the opening. They shorten the unsupported bridge under
// the bar (clip_gap - 2 * this) so it sags less when printed. Set to 0 for a square opening.
clip_gap_chamfer = 1; // mm
// Like the original, only a frame around the opening is clip_thickness; the rest of the arch is one
// extrusion line thinner. The step is on the inward-facing side, so the outer face stays flush.
clip_frame_border = 1; // mm, width of the full-thickness frame around the opening
clip_thin_thickness = clip_thickness - 0.4; // mm

// Small pins:
// Rising from the tray floor up to the rim, centered across the width and inset from each end.
pin_inset = 7; // mm
pin_radius = 0.5; // mm

// LED windows:
// A small hole through the floor over each status LED of the sensor, so its light shows through the
// face. Each LED sits on the centerline, further towards its end than the pin. The hole goes through
// any icon in the way.
led_offset = 3; // mm, from the pin towards the end
led_hole_diameter = 1; // mm

// Icons engraved into the face:
// The recess can be felt, and printing the two layers above it in another filament colors the icon (see
// the README). Icons are SVG path strings drawn on the 24 x 24 grid of Material Design Icons. Each half of
// the face has two slots side by side, starting from its end: the outer slot (nearer the end) is for
// the short-press action and the inner one for the long-press action. A single icon always takes the
// outer slot, so it is in the same place when feeling for it in the dark.
icon_size = 12; // mm, the whole 24 x 24 grid; one grid unit is then 0.5 mm, about the finest detail a 0.4 mm nozzle reproduces
icon_gap = 0; // mm, between the two slots of a half (icons already keep a 2-unit margin inside their grid)
icon_end_margin = 1; // mm, from the end of the tile to the grid of the outer slot
// One 0.2 mm first layer plus two 0.12 mm layers, so the bottom of the engraving falls on a layer boundary.
icon_depth = 0.44; // mm
// Optional dot in the outer slot of a half that has no icons (gira_tile(empty_marker = true)).
empty_marker_diameter = 2; // mm

// Configuration Block
///////////////////////////////////////////////////////////////////////////////////////////////////

cavity_length = length - 2 * wall_thickness;
cavity_width = width - 2 * wall_thickness;
cavity_depth = thickness - floor_thickness;

// Plan-view outline of the tile.
module footprint_2d() {
  offset(r = corner_radius)
    square([length - 2 * corner_radius, width - 2 * corner_radius], center = true);
}

// Center of an icon slot along the length, as seen on the face. Pass side = -1 for the left half or 1
// for the right half, and slot = 0 for the outer (short-press) slot or 1 for the inner (long-press) one.
function icon_slot_x(side, slot) =
  side * (length / 2 - icon_end_margin - icon_size / 2 - slot * (icon_size + icon_gap));

// Applies a color to the children, or leaves them as they are when it is undef.
module optional_color(c) {
  if (is_undef(c))
    children();
  else
    color(c)
      children();
}

// Solids cut out of the face for the icons, each optionally colored by its slot (outer, inner).
module engravings(left, right, empty_marker, slot_colors) {
  // The face is seen from below (-z), which swaps left and right, so the marks are laid out as seen
  // when looking at the installed tile and then mirrored in x.
  mirror([1, 0, 0])
    translate([0, 0, -eps])
      for (side = [-1, 1]) {
        icons = side < 0 ? left : right;

        if (len(icons) == 0 && empty_marker)
          optional_color(slot_colors[0])
            translate([icon_slot_x(side, 0), 0])
              cylinder(h = icon_depth + eps, d = empty_marker_diameter);

        for (slot = [0 : 1 : len(icons) - 1])
          optional_color(slot_colors[slot])
            translate([icon_slot_x(side, slot), 0])
              linear_extrude(icon_depth + eps)
                svg_icon_2d(icons[slot], icon_size);
      }
}

// Dashed outline of a square, centered on the origin.
module dashed_square_2d(size, line = 0.15, dash = 0.6, gap = 0.4) {
  for (angle = [0, 90, 180, 270])
    rotate(angle)
      for (k = [0 : floor(size / (dash + gap)) - 1])
        translate([-size / 2 + gap / 2 + k * (dash + gap), size / 2 - line])
          square([dash, line]);
}

// Dashed outlines of the grid of every icon slot, just below the face.
module slot_outlines() {
  translate([0, 0, -0.1])
    linear_extrude(0.05)
      for (side = [-1, 1], slot = [0, 1])
        translate([icon_slot_x(side, slot), 0])
          dashed_square_2d(icon_size);
}

// Solid plate with the tray cavity cut out of the top, the icons engraved into the face and the LED
// windows through the floor.
module tray(left, right, empty_marker, slot_colors) {
  difference() {
    linear_extrude(thickness)
      footprint_2d();

    translate([0, 0, floor_thickness])
      linear_extrude(thickness)
        square([cavity_length, cavity_width], center = true);

    engravings(left, right, empty_marker, slot_colors);

    for (x_side = [-1, 1])
      translate([x_side * (length / 2 - pin_inset + led_offset), 0, -eps])
        cylinder(h = floor_thickness + 2 * eps, d = led_hole_diameter);
  }
}

// 2D arch profile of one clip (y up from the lip); extruded into 3D by end_clip().
module clip_profile_2d() {
  difference() {
    // Rectangle with its two top corners rounded.
    hull() {
      translate([-clip_width / 2, 0])
        square([clip_width, clip_height - clip_corner_radius]);

      for (side = [-1, 1])
        translate([side * (clip_width / 2 - clip_corner_radius), clip_height - clip_corner_radius])
          circle(clip_corner_radius);
    }

    // Opening between the legs, with its top corners chamfered.
    opening_top = clip_height - clip_bar_height;
    polygon([
      [-clip_gap / 2, -1],
      [clip_gap / 2, -1],
      [clip_gap / 2, opening_top - clip_gap_chamfer],
      [clip_gap / 2 - clip_gap_chamfer, opening_top],
      [-clip_gap / 2 + clip_gap_chamfer, opening_top],
      [-clip_gap / 2, opening_top - clip_gap_chamfer],
    ]);
  }
}

// Extrudes a 2D profile (y up from the floor) into a slab of the given thickness, flush with the
// outer face of one short end and growing inward.
module end_slab(x_side, slab_thickness) {
  translate([x_side * (length - slab_thickness) / 2, 0, floor_thickness])
    rotate([90, 0, 90])
      linear_extrude(slab_thickness, center = true)
        children();
}

// Builds the raised lip and the arch clip on one short end of the tile. Pass x_side = -1 for the
// left end or 1 for the right end.
module end_clip(x_side) {
  base_height = cavity_depth + lip_height;

  intersection() {
    // Trims the full-width base to the rounded corners of the footprint.
    linear_extrude(thickness + lip_height + clip_height)
      footprint_2d();

    union() {
      // Full-thickness base. It starts at the tray floor, so it is both the lip and the cavity fill
      // under a clip that is thicker than the wall.
      end_slab(x_side, clip_thickness)
        translate([-width / 2, 0])
          square([width, base_height]);

      // The whole arch at the thinner thickness.
      end_slab(x_side, clip_thin_thickness)
        translate([0, base_height - eps])
          clip_profile_2d();

      // The full-thickness frame around the opening.
      end_slab(x_side, clip_thickness)
        translate([0, base_height - eps])
          intersection() {
            clip_profile_2d();
            translate([-clip_gap / 2 - clip_frame_border, 0])
              square([clip_gap + 2 * clip_frame_border,
                      clip_height - clip_bar_height + clip_frame_border]);
          }
    }
  }
}

module pin(x_side) {
  translate([x_side * (length / 2 - pin_inset), 0, floor_thickness])
    cylinder(h = cavity_depth, r = pin_radius);
}

// The whole tile. `left` and `right` are the icons of each half as seen on the installed face: lists
// of zero, one or two SVG path strings, short-press first. Pass empty_marker = true to engrave a small
// dot on a half without icons. `slot_colors` ([outer, inner]) colors the engravings on screen only;
// buttons leave it unset so an exported 3MF carries no colors a slicer could take as extra filaments.
// `show_slots` draws a dashed outline around the 24 x 24 grid of all four slots, just below the face.
// It is a background (%) object: shown in the preview (F5) only, never rendered or exported.
module gira_tile(left = [], right = [], empty_marker = false, slot_colors = undef, show_slots = false) {
  assert(len(left) <= 2 && len(right) <= 2, "Each half of the tile takes at most two icons");

  $fn = tile_fn;

  tray(left, right, empty_marker, slot_colors);

  if (show_slots)
    %slot_outlines();

  for (x_side = [-1, 1]) {
    end_clip(x_side);
    pin(x_side);
  }
}

// Preview when this file is opened on its own (a button file that loads it with `use` skips this):
// both slots of both halves, with the short-press (outer) and long-press (inner) slots colored apart.

gira_tile(left = [mdi_gesture_tap(), mdi_gesture_tap_hold()],
          right = [mdi_gesture_tap(), mdi_gesture_tap_hold()],
          slot_colors = ["MediumSeaGreen", "DarkOrange"], show_slots = true);
