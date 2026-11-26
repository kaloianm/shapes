// Minimal SVG path reader: turns the `d` attribute of an SVG <path> into a 2D shape.
//
// Supports every path command (M L H V C S Q T A Z, absolute and relative, with implicit repeats and
// compact number and arc-flag syntax). Curves and arcs are flattened into short straight segments.
//
// Subpaths are combined with OpenSCAD's even-odd rule, while SVG fills with the nonzero rule by
// default. The two only differ where subpaths overlap and wind the same way, which Material Design
// Icons avoid; check the render of a new icon anyway.

// Segments per Bezier curve and per full turn of an arc.
_svg_curve_steps = 16;
_svg_arc_steps = 64;

_svg_commands = "MmLlHhVvCcSsQqTtAaZz";
_svg_arities = [2, 2, 2, 2, 1, 1, 1, 1, 6, 6, 4, 4, 4, 4, 2, 2, 7, 7, 0, 0];

// An icon drawn on a square grid (24 x 24 for Material Design Icons), scaled to `size` mm and centered
// on the origin, with y pointing up.
module svg_icon_2d(d, size, grid = 24) {
  subpaths = svg_path_subpaths(d);
  counts = [for (sp = subpaths) len(sp)];
  starts = [for (k = [0 : 1 : len(counts) - 1]) _svg_sum(counts, k)];

  if (len(subpaths) > 0)
    polygon(
      [for (sp = subpaths) for (p = sp) [p.x - grid / 2, grid / 2 - p.y] * size / grid],
      [for (k = [0 : len(counts) - 1]) [for (j = [0 : counts[k] - 1]) starts[k] + j]]);
}

// The closed subpaths of a path, each a list of points in SVG coordinates (y pointing down).
function svg_path_subpaths(d) = _svg_walk(_svg_segments(_svg_tokenize(d)));

///////////////////////////////////////////////////////////////////////////////////////////////////
// Tokenizer: a flat list of command letters (strings) and numbers.

function _svg_is_digit(c) = c != undef && ord(c) >= 48 && ord(c) <= 57;
function _svg_is_separator(c) = c == " " || c == "," || c == "\n" || c == "\t" || c == "\r";
function _svg_is_command(c) = len(search(c, _svg_commands)) > 0;
function _svg_arity(c) = _svg_arities[search(c, _svg_commands)[0]];

function _svg_digits_end(s, i) = _svg_is_digit(s[i]) ? _svg_digits_end(s, i + 1) : i;
function _svg_digits_value(s, from, to, acc = 0) =
  from >= to ? acc : _svg_digits_value(s, from + 1, to, acc * 10 + ord(s[from]) - 48);

// [value, index after the number] for the number starting at s[i].
function _svg_number(s, i) =
  let(
    sign = s[i] == "-" ? -1 : 1,
    int_from = s[i] == "-" || s[i] == "+" ? i + 1 : i,
    int_to = _svg_digits_end(s, int_from),
    has_fraction = s[int_to] == ".",
    fraction_to = has_fraction ? _svg_digits_end(s, int_to + 1) : int_to,
    fraction = has_fraction
      ? _svg_digits_value(s, int_to + 1, fraction_to) / pow(10, fraction_to - int_to - 1)
      : 0,
    has_exponent = s[fraction_to] == "e" || s[fraction_to] == "E",
    exponent_sign = has_exponent && s[fraction_to + 1] == "-" ? -1 : 1,
    exponent_from = !has_exponent ? fraction_to
      : s[fraction_to + 1] == "-" || s[fraction_to + 1] == "+" ? fraction_to + 2
      : fraction_to + 1,
    exponent_to = has_exponent ? _svg_digits_end(s, exponent_from) : fraction_to,
    exponent = has_exponent ? exponent_sign * _svg_digits_value(s, exponent_from, exponent_to) : 0
  )
  [sign * (_svg_digits_value(s, int_from, int_to) + fraction) * pow(10, exponent),
   max(exponent_to, i + 1)];

// `command` and `index` track the current command and the position of the next number in its
// parameter list, because arc flags may be written as single digits with no separator ("a1 1 0 011 1").
function _svg_tokenize(s, i = 0, command = "", index = 0, tokens = []) =
  i >= len(s) ? tokens
  : _svg_is_separator(s[i]) ? _svg_tokenize(s, i + 1, command, index, tokens)
  : _svg_is_command(s[i]) ? _svg_tokenize(s, i + 1, s[i], 0, concat(tokens, [s[i]]))
  : (command == "A" || command == "a") && (index % 7 == 3 || index % 7 == 4)
    ? _svg_tokenize(s, i + 1, command, index + 1, concat(tokens, [ord(s[i]) - 48]))
  : _svg_tokenize(s, _svg_number(s, i)[1], command, index + 1,
                  concat(tokens, [_svg_number(s, i)[0]]));

///////////////////////////////////////////////////////////////////////////////////////////////////
// Segments: [command, parameters] with implicit repeats expanded. Extra pairs after M or m are
// line-to commands, as the SVG spec defines.

function _svg_segments(tokens) =
  let(commands = [for (i = [0 : 1 : len(tokens) - 1]) if (is_string(tokens[i])) i])
  [for (j = [0 : 1 : len(commands) - 1])
     let(
       command = tokens[commands[j]],
       first = commands[j] + 1,
       end = j + 1 < len(commands) ? commands[j + 1] : len(tokens),
       arity = _svg_arity(command)
     )
     if (arity == 0) [command, []]
     else for (g = [0 : 1 : floor((end - first) / arity) - 1])
       [g == 0 ? command : command == "M" ? "L" : command == "m" ? "l" : command,
        [for (q = [0 : arity - 1]) tokens[first + g * arity + q]]]];

///////////////////////////////////////////////////////////////////////////////////////////////////
// Walker: follows the segments and collects the points of each subpath.

function _svg_upper(c) = ord(c) >= 97 ? chr(ord(c) - 32) : c;

// One segment: [kind, new points, new position, new subpath start, new last control point], where kind
// is "M" (start a subpath), "Z" (close it) or "L" (extend it).
function _svg_step(segment, pos, start, control, previous) =
  let(
    command = _svg_upper(segment[0]),
    a = segment[1],
    origin = segment[0] == command ? [0, 0] : pos
  )
  command == "M" ? let(p = origin + [a[0], a[1]]) ["M", [p], p, p, p]
  : command == "L" ? let(p = origin + [a[0], a[1]]) ["L", [p], p, start, p]
  : command == "H" ? let(p = [origin.x + a[0], pos.y]) ["L", [p], p, start, p]
  : command == "V" ? let(p = [pos.x, origin.y + a[0]]) ["L", [p], p, start, p]
  : command == "C" ?
    let(c1 = origin + [a[0], a[1]], c2 = origin + [a[2], a[3]], p = origin + [a[4], a[5]])
    ["L", _svg_cubic(pos, c1, c2, p), p, start, c2]
  : command == "S" ?
    let(
      c1 = previous == "C" || previous == "S" ? 2 * pos - control : pos,
      c2 = origin + [a[0], a[1]],
      p = origin + [a[2], a[3]]
    )
    ["L", _svg_cubic(pos, c1, c2, p), p, start, c2]
  : command == "Q" ?
    let(c1 = origin + [a[0], a[1]], p = origin + [a[2], a[3]])
    ["L", _svg_quadratic(pos, c1, p), p, start, c1]
  : command == "T" ?
    let(c1 = previous == "Q" || previous == "T" ? 2 * pos - control : pos, p = origin + [a[0], a[1]])
    ["L", _svg_quadratic(pos, c1, p), p, start, c1]
  : command == "A" ?
    let(p = origin + [a[5], a[6]])
    ["L", _svg_arc(pos, a[0], a[1], a[2], a[3], a[4], p), p, start, p]
  : ["Z", [], start, start, start];

function _svg_walk(segments, i = 0, pos = [0, 0], start = [0, 0], control = [0, 0], previous = "",
                   current = [], done = []) =
  i >= len(segments) ? _svg_finish(done, current)
  : let(step = _svg_step(segments[i], pos, start, control, previous), kind = step[0])
    _svg_walk(segments, i + 1, step[2], step[3], step[4], _svg_upper(segments[i][0]),
              kind == "L" ? concat(current, step[1]) : kind == "M" ? step[1] : [step[2]],
              kind == "L" ? done : _svg_finish(done, current));

// Adds a subpath to the finished ones, without repeated points, if it still encloses an area.
function _svg_finish(done, points) =
  let(
    kept = [for (k = [0 : 1 : len(points) - 1])
              if (k == 0 || norm(points[k] - points[k - 1]) > 1e-6) points[k]],
    open = len(kept) > 1 && norm(kept[len(kept) - 1] - kept[0]) <= 1e-6
      ? [for (k = [0 : len(kept) - 2]) kept[k]]
      : kept
  )
  len(open) >= 3 ? concat(done, [open]) : done;

///////////////////////////////////////////////////////////////////////////////////////////////////
// Curves, each returned without its first point (the current position).

function _svg_cubic(p0, p1, p2, p3) =
  [for (k = [1 : _svg_curve_steps])
     let(t = k / _svg_curve_steps, u = 1 - t)
     u * u * u * p0 + 3 * u * u * t * p1 + 3 * u * t * t * p2 + t * t * t * p3];

function _svg_quadratic(p0, p1, p2) =
  [for (k = [1 : _svg_curve_steps])
     let(t = k / _svg_curve_steps, u = 1 - t)
     u * u * p0 + 2 * u * t * p1 + t * t * p2];

// Elliptical arc from p1 to p2, converted from SVG's endpoint form to a center and angles as described
// in the SVG spec (https://www.w3.org/TR/SVG2/implnote.html#ArcConversionEndpointToCenter).
function _svg_arc(p1, rx_in, ry_in, rotation, large_arc, sweep, p2) =
  norm(p2 - p1) < 1e-9 ? []
  : rx_in == 0 || ry_in == 0 ? [p2]
  : let(
      c = cos(rotation),
      s = sin(rotation),
      h = (p1 - p2) / 2,
      x1 = c * h.x + s * h.y,
      y1 = -s * h.x + c * h.y,
      // Radii too small to reach p2 are scaled up just enough, as the spec requires.
      lambda = (x1 * x1) / (rx_in * rx_in) + (y1 * y1) / (ry_in * ry_in),
      scale = lambda > 1 ? sqrt(lambda) : 1,
      rx = abs(rx_in) * scale,
      ry = abs(ry_in) * scale,
      numerator = rx * rx * ry * ry - rx * rx * y1 * y1 - ry * ry * x1 * x1,
      denominator = rx * rx * y1 * y1 + ry * ry * x1 * x1,
      coefficient = (large_arc != sweep ? 1 : -1) * sqrt(max(0, numerator / denominator)),
      cx1 = coefficient * rx * y1 / ry,
      cy1 = -coefficient * ry * x1 / rx,
      center = [c * cx1 - s * cy1, s * cx1 + c * cy1] + (p1 + p2) / 2,
      angle1 = atan2((y1 - cy1) / ry, (x1 - cx1) / rx),
      angle2 = atan2((-y1 - cy1) / ry, (-x1 - cx1) / rx),
      raw = angle2 - angle1,
      delta = sweep == 0 && raw > 0 ? raw - 360 : sweep != 0 && raw < 0 ? raw + 360 : raw,
      n = max(2, ceil(abs(delta) / 360 * _svg_arc_steps))
    )
    [for (k = [1 : n])
       k == n ? p2
       : let(angle = angle1 + delta * k / n)
         center + [c * rx * cos(angle) - s * ry * sin(angle), s * rx * cos(angle) + c * ry * sin(angle)]];

function _svg_sum(values, n) = n <= 0 ? 0 : values[n - 1] + _svg_sum(values, n - 1);
