# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * Tests over every shipped theme, run by `jennifer test src/catalog_test.j`.
 *
 * A theme file is twenty-eight colours handed to a positional builder, which a
 * copy-paste gets quietly wrong: a name still pointing at the theme it was
 * copied from, one palette pasted into both modes, the pair the wrong way
 * round. None of those stops a build. These checks catch them for all themes
 * at once, then hold every theme to the contrast it promises.
 * @module catalog_test
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use testing;
use lists;
use strings;
use regex;

import "./model.j" as model;
import "./colour.j" as colour;
import "./layer.j" as layer;

# The palette pairs each theme must keep at its `minContrast`: text on the
# ground it sits on. `selection` and `shadow` are translucent and not measured.
def const PAIRS as list of string init [
    "text/bg",
    "muted/bg",
    "heading/bg",
    "accent/bg",
    "codeText/codeBg",
    "onAccent/accent"
];

# Shipped values below their theme's minimum, found when the deck was built
# (2026-12-15). Each is `theme mode fg/bg`. They are kept as the apps show them
# until a decision is made per value: changing one changes an app's output.
# Anything not listed here fails.
def const KNOWN_SHORTFALLS as list of string init [
    "grimoire light muted/bg",
    "nordic light muted/bg",
    "nordic light accent/bg",
    "nordic light onAccent/accent",
    "carbon light accent/bg",
    "carbon light onAccent/accent",
    "solar light muted/bg",
    "solar light heading/bg",
    "solar light accent/bg"
];

# schemes is a theme's two palettes with their mode names.
func schemes(t as model.Theme) {
    return {"light": $t.light, "dark": $t.dark};
}

func testTwentyEightThemesWithUniqueNames() {
    def names as list of string;
    for (def t in all()) {
        testing.assertFalse(lists.contains($names, $t.name));
        $names[] = $t.name;
    }
    testing.assertEqual(
        lists.sort($names),
        [
            "brass",
            "carbon",
            "contrast",
            "crimson",
            "dusk",
            "ember",
            "fern",
            "fuchsia",
            "glacier",
            "grimoire",
            "harvest",
            "ivy",
            "jennifer",
            "meridian",
            "newsprint",
            "nocturne",
            "nordic",
            "obsidian",
            "orchid",
            "pastel",
            "plain",
            "sage",
            "sepia",
            "sixtyfour",
            "solar",
            "spectrum",
            "terminal",
            "wave"
        ]);
}

func testEveryThemeIsDescribed() {
    for (def t in all()) {
        testing.assertTrue(regex.matches('^[a-z][a-z0-9]*$', $t.name));
        testing.assertNotEqual($t.label, "");
        testing.assertNotEqual($t.description, "");
    }
}

func testEveryColourIsUsable() {
    for (def t in all()) {
        for (def mode in ["light", "dark"]) {
            def p as model.Palette init schemes($t)[$mode];
            for (def slot in model.SLOTS) {
                testing.assertTrue(colour.isColour(model.slotOf($p, $slot)));
            }
            for (def slot in [
                "bg",
                "text",
                "muted",
                "heading",
                "accent",
                "onAccent",
                "codeText",
                "codeBg"
            ]) {
                testing.assertTrue(colour.isOpaqueHex(model.slotOf($p, $slot)));
            }
        }
        for (def token in model.SYNTAX_TOKENS) {
            testing.assertTrue(colour.isOpaqueHex(model.tokenOf($t.syntaxLight, $token)));
            testing.assertTrue(colour.isOpaqueHex(model.tokenOf($t.syntaxDark, $token)));
        }
    }
}

# Which way round the palettes go is invisible in the source and obvious the
# moment a page renders.
func testLightIsLightAndDarkIsDark() {
    for (def t in all()) {
        testing.assertTrue(colour.luminance($t.light.bg) > 0.5);
        testing.assertTrue(colour.luminance($t.dark.bg) < 0.2);
        testing.assertNotEqual($t.light.text, $t.dark.text);
    }
}

func testTheMetricsAndFontsAreSane() {
    for (def t in all()) {
        testing.assertTrue($t.radius >= 0 and $t.radius <= 16);
        testing.assertTrue($t.contentWidth >= 600 and $t.contentWidth <= 860);
        testing.assertTrue(model.isRole($t.fonts.body));
        testing.assertTrue(model.isRole($t.fonts.heading));
        testing.assertTrue(model.isRole($t.fonts.mono));
        testing.assertTrue($t.minContrast == model.AA or $t.minContrast == model.AAA);
    }
}

func testEveryOverrideSetsSomething() {
    for (def t in all()) {
        for (def key in $t.overrides) {
            def dot as int init strings.indexOf($key, ".");
            testing.assertTrue($dot > 0);
            testing.assertTrue(layer.isLayer($key[..$dot]));
            testing.assertTrue(layer.isOverridePath($key[$dot + 1..]));
        }
    }
}

# Every pair at the theme's minimum, in every layer, except the known
# shortfalls; and a known shortfall that has been fixed must leave the list.
# below lists the pairs of one palette under a minimum, as `theme mode pair`.
func below(t as model.Theme, p as model.Palette, mode as string) {
    def out as list of string;
    for (def pair in PAIRS) {
        def parts as list of string init strings.split($pair, "/");
        def ratio as float init colour.contrast(
            model.slotOf($p, $parts[0]),
            model.slotOf($p, $parts[1]));
        if ($ratio < $t.minContrast) {
            $out[] = $t.name + " " + $mode + " " + $pair;
        }
    }
    return $out;
}

# shortfalls lists one theme's pairs under its minimum in every layer; print's
# dark scheme is its light one, so it is measured once.
func shortfalls(t as model.Theme) {
    def out as list of string;
    for (def name in model.LAYERS) {
        def r as model.Resolved init layer.forLayer($t, $name);
        def ids as list of string init below($t, $r.light, "light");
        if ($name != "print") {
            $ids = lists.concat($ids, below($t, $r.dark, "dark"));
        }
        for (def id in $ids) {
            if (not lists.contains($out, $id)) {
                $out[] = $id;
            }
        }
    }
    return $out;
}

func testPalettesKeepTheirContrast() {
    def found as list of string;
    for (def t in all()) {
        $found = lists.concat($found, shortfalls($t));
    }
    def unexpected as list of string;
    for (def id in $found) {
        if (not lists.contains(KNOWN_SHORTFALLS, $id)) {
            $unexpected[] = $id;
        }
    }
    def fixed as list of string;
    for (def id in KNOWN_SHORTFALLS) {
        if (not lists.contains($found, $id)) {
            $fixed[] = $id;
        }
    }
    testing.assertEqual($unexpected, []);
    testing.assertEqual($fixed, []);
}

func testCodeColoursReachTheMinimumInEveryLayer() {
    for (def t in all()) {
        for (def name in model.LAYERS) {
            def r as model.Resolved init layer.forLayer($t, $name);
            for (def token in model.SYNTAX_TOKENS) {
                testing.assertTrue(
                    colour.contrast(model.tokenOf($r.syntaxLight, $token), $r.light.codeBg) >=
                        $t.minContrast);
                testing.assertTrue(
                    colour.contrast(model.tokenOf($r.syntaxDark, $token), $r.dark.codeBg) >=
                        $t.minContrast);
            }
        }
    }
}

# A PDF writer reads #rrggbb only: every slot of the print palette but the two
# translucent ones.
func testThePrintPaletteIsSixDigitHex() {
    for (def t in all()) {
        def r as model.Resolved init layer.forLayer($t, "print");
        for (def slot in model.SLOTS) {
            if ($slot != "selection" and $slot != "shadow") {
                testing.assertTrue(colour.isHex6(model.slotOf($r.light, $slot)));
            }
        }
    }
}

# A layer changes only what its medium forces: the accent and the font roles
# stay the theme's in every layer.
func testLayersKeepTheLook() {
    for (def t in all()) {
        for (def name in model.LAYERS) {
            def r as model.Resolved init layer.forLayer($t, $name);
            testing.assertEqual($r.light.accent, $t.light.accent);
            testing.assertEqual($r.fontBody, layer.roleFont($name, $t.fonts.body));
            testing.assertEqual($r.fontHeading, layer.roleFont($name, $t.fonts.heading));
            testing.assertEqual($r.fontMono, layer.roleFont($name, $t.fonts.mono));
        }
    }
}
