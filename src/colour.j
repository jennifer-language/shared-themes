# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * Colours as values: which notations a theme may use, hex to channels and
 * back, the WCAG 2 contrast ratio, and the two ways a colour is mixed.
 *
 * Merged from grimoire (`parseHex`, `tint`) and cantrip (`hexRgb`,
 * `luminance`, `contrast`, `legible`). Each keeps its own rounding, so neither
 * app's output moves when it switches to this deck: `tint` floors, as
 * grimoire's heading bars always have, and `mix` rounds, as cantrip's legible
 * code colours always have.
 * @module colour
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use strings;
use regex;
use convert;
use math;
use io;

import "./model.j" as model;

/**
 * One colour as three 0-255 channels, what a PDF writer takes.
 * @field r {int} red, 0-255
 * @field g {int} green, 0-255
 * @field b {int} blue, 0-255
 */
export def struct Rgb {
    r as int,
    g as int,
    b as int
};

# A hex colour: three, four, six or eight digits.
def const HEX_COLOUR as string init '^#([0-9a-fA-F]{3,4}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$';

# A functional colour; its arguments are numbers, units and separators only.
def const FUNCTION_COLOUR as string init '^(rgb|rgba|hsl|hsla)\([0-9.,% /deg-]+\)$';

# The six-digit hex form a PDF writer reads.
def const HEX6 as string init '^#[0-9a-fA-F]{6}$';

# An opaque hex colour, short or long: the forms `parse` reads.
def const OPAQUE_HEX as string init '^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$';

/**
 * Whether a string is a CSS colour a theme may use.
 * @param value {string} the candidate
 * @return {bool} true for hex (3, 4, 6 or 8 digits) or an `rgb()` / `rgba()` /
 *     `hsl()` / `hsla()` form
 */
export func isColour(value as string) as bool {
    return regex.matches(HEX_COLOUR, $value) or regex.matches(FUNCTION_COLOUR, $value);
}

/**
 * Whether a colour is written `#rrggbb`, the one form a PDF writer reads.
 * @param value {string} the candidate
 * @return {bool} true for six hex digits after a `#`
 */
export func isHex6(value as string) as bool {
    return regex.matches(HEX6, $value);
}

/**
 * Whether a colour is an opaque hex colour, `#rgb` or `#rrggbb`: one that has
 * a single colour to measure.
 * @param value {string} the candidate
 * @return {bool} true when `parse` reads it
 */
export func isOpaqueHex(value as string) as bool {
    return regex.matches(OPAQUE_HEX, $value);
}

/**
 * Parse an opaque hex colour into its channels. A three-digit `#rgb` is
 * expanded; case does not matter.
 * @param hex {string} the colour, `#rgb` or `#rrggbb`
 * @return {Rgb} the channels
 * @throws {Error} kind "theme" for any other notation
 */
export func parse(hex as string) as Rgb {
    def value as string init strings.trim($hex);
    if (not isOpaqueHex($value)) {
        throw themeError("not an opaque hex colour: \"" + $hex + "\"");
    }
    def bare as string init strings.lower($value[1..]);
    if (len($bare) == 3) {
        def wide as string init "";
        for (def ch in strings.chars($bare)) {
            $wide = $wide + $ch + $ch;
        }
        $bare = $wide;
    }
    return Rgb{r: pair($bare, 0), g: pair($bare, 2), b: pair($bare, 4)};
}

/**
 * Write channels as a `#rrggbb` colour.
 * @param c {Rgb} the channels, each 0-255
 * @return {string} the colour, lower-case
 */
export func toHex(c as Rgb) as string {
    return "#" + hexPair($c.r) + hexPair($c.g) + hexPair($c.b);
}

/**
 * Mix a colour toward white, keeping `percent` of it, rounding down. What
 * turns an accent into a fill light enough to read black text on, and to
 * survive a monochrome printer (grimoire's printed heading bars).
 * @param c {Rgb} the colour
 * @param percent {int} how much of the colour to keep, clamped to 0-100
 * @return {Rgb} the tinted colour
 */
export func tint(c as Rgb, percent as int) as Rgb {
    def keep as int init $percent;
    if ($keep < 0) {
        $keep = 0;
    }
    if ($keep > 100) {
        $keep = 100;
    }
    def rest as int init 100 - $keep;
    return Rgb{
        r: ($c.r * $keep + 255 * $rest) // 100,
        g: ($c.g * $keep + 255 * $rest) // 100,
        b: ($c.b * $keep + 255 * $rest) // 100
    };
}

/**
 * Mix a colour toward another, keeping `percent` of it, rounding to nearest.
 * @param c {Rgb} the colour
 * @param target {Rgb} the colour it moves toward
 * @param percent {int} how much of `c` stays, clamped to 0-100
 * @return {Rgb} the mixed colour
 */
export func mix(c as Rgb, target as Rgb, percent as int) as Rgb {
    def keep as int init $percent;
    if ($keep < 0) {
        $keep = 0;
    }
    if ($keep > 100) {
        $keep = 100;
    }
    return Rgb{
        r: mixChannel($c.r, $target.r, $keep),
        g: mixChannel($c.g, $target.g, $keep),
        b: mixChannel($c.b, $target.b, $keep)
    };
}

/**
 * A colour's relative luminance, as WCAG 2 defines it.
 * @param hex {string} an opaque hex colour
 * @return {float} 0 for black to 1 for white
 * @throws {Error} kind "theme" when it is not an opaque hex colour
 */
export func luminance(hex as string) as float {
    def c as Rgb init parse($hex);
    return 0.2126 * linear($c.r) + 0.7152 * linear($c.g) + 0.0722 * linear($c.b);
}

/**
 * The contrast ratio of two colours, as WCAG 2 defines it.
 * @param a {string} one opaque hex colour
 * @param b {string} the other
 * @return {float} 1 (no contrast) to 21 (black on white)
 * @throws {Error} kind "theme" when either is not an opaque hex colour
 */
export func contrast(a as string, b as string) as float {
    def la as float init luminance($a);
    def lb as float init luminance($b);
    if ($la < $lb) {
        def swap as float init $la;
        $la = $lb;
        $lb = $swap;
    }
    return ($la + 0.05) / ($lb + 0.05);
}

/**
 * A colour made legible on a background: the colour itself when it already
 * reaches the ratio, else the first mix of it toward black (on a light
 * background) or white (on a dark one), in steps of 5%, that does.
 * @param fg {string} the colour wanted, an opaque hex colour
 * @param bg {string} the background it sits on, an opaque hex colour
 * @param minimum {float} the contrast ratio to reach
 * @return {string} the colour as given, or a `#rrggbb` mix that reaches the ratio
 * @throws {Error} kind "theme" when either is not an opaque hex colour
 */
export func legible(fg as string, bg as string, minimum as float) as string {
    if (contrast($fg, $bg) >= $minimum) {
        return $fg;
    }
    def towards as Rgb init Rgb{r: 255, g: 255, b: 255};
    if (contrast("#000000", $bg) > contrast("#ffffff", $bg)) {
        $towards = Rgb{r: 0, g: 0, b: 0};
    }
    def c as Rgb init parse($fg);
    def out as string init $fg;
    for (def keep as int init 95; $keep >= 0; $keep = $keep - 5) {
        $out = toHex(mix($c, $towards, $keep));
        if (contrast($out, $bg) >= $minimum) {
            return $out;
        }
    }
    return $out;
}

/**
 * A set of code colours made legible on a code background, token by token.
 * @param s {model.Syntax} the code colours
 * @param bg {string} the code background, an opaque hex colour
 * @param minimum {float} the contrast ratio each token must reach
 * @return {model.Syntax} the adjusted colours
 * @throws {Error} kind "theme" when a colour is not an opaque hex colour
 */
export func legibleSyntax(s as model.Syntax, bg as string, minimum as float) as model.Syntax {
    return model.Syntax{
        comment: legible($s.comment, $bg, $minimum),
        keyword: legible($s.keyword, $bg, $minimum),
        typeName: legible($s.typeName, $bg, $minimum),
        literal: legible($s.literal, $bg, $minimum),
        quoted: legible($s.quoted, $bg, $minimum),
        number: legible($s.number, $bg, $minimum),
        variable: legible($s.variable, $bg, $minimum),
        symbol: legible($s.symbol, $bg, $minimum),
        builtin: legible($s.builtin, $bg, $minimum),
        title: legible($s.title, $bg, $minimum)
    };
}

# linear is one sRGB channel, linearised.
func linear(v as int) {
    def c as float init $v / 255;
    if ($c <= 0.04045) {
        return $c / 12.92;
    }
    return math.pow(($c + 0.055) / 1.055, 2.4);
}

# mixChannel moves one channel toward a target, rounding to nearest.
func mixChannel(value as int, target as int, keep as int) {
    return ($value * $keep + $target * (100 - $keep) + 50) // 100;
}

# pair reads two hex digits of a six-digit colour (already checked).
func pair(bare as string, at as int) {
    return convert.toInt($bare[$at..$at + 2], 16);
}

# hexPair writes one channel as two lower-case hex digits.
func hexPair(v as int) {
    def digits as string init io.sprintf("%d|base=16", $v);
    if (len($digits) < 2) {
        return "0" + $digits;
    }
    return $digits;
}

# themeError is the error this deck throws for a bad name or value.
func themeError(message as string) {
    return Error{kind: "theme", message: $message, file: "", line: 0, col: 0};
}
