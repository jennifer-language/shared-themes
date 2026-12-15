#!/usr/bin/env -S jennifer run
# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * Check that the deck still agrees with the themes grimoire and cantrip carry
 * today, until each migrates to the deck (then its half goes).
 *
 * Reads the apps from their sibling checkouts in the workspace
 * (`../../apps/grimoire`, `../../apps/cantrip` from the repository root), so `tools/check.sh` runs it
 * only when both are there; CI does not check them out.
 *
 * - **grimoire:** every value of its eleven themes, and its stylesheet carries
 *   the deck's palette rows and the deck's code colours before adjustment.
 * - **cantrip:** every value of its thirteen themes through the mapping
 *   (`background` is `bg`, `quoteBar` is `border`, ...), its slide fonts, and
 *   its code colours on screen and in print, which the deck's `slides` and
 *   `print` layers make legible the same way.
 *
 * The differences the migration brings on purpose are listed in `EXPECTED`
 * and reported, not failed.
 *
 * Usage: `jennifer run tools/agree.j` from the repository root.
 * @module agree
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use io;
use lists;
use strings;

import "../src/themes.j" as themes;
import "../src/model.j" as model;
import "../src/css.j" as css;
import "../../../apps/grimoire/src/theme.j" as gtheme;
import "../../../apps/grimoire/src/palette.j" as gpalette;
import "../../../apps/cantrip/src/theme.j" as ctheme;

# Differences the migration brings on purpose, as `app theme mode field`.
#
# cantrip's own themes printed a quote's rule in their border colour where the
# grimoire-matched ones print it in the accent; and `plain` printed a darker
# code shade from its dark mode than from its light one. The print layer is
# the light scheme for every mode, and step 2 picks one token for the rule.
# The plain-dark print code colours follow from its print code shade.
def const EXPECTED as list of string init [
    "cantrip plain light printQuoteBar",
    "cantrip plain dark printQuoteBar",
    "cantrip plain dark printCodeBg",
    "cantrip plain dark printSyntax",
    "cantrip solar light printQuoteBar",
    "cantrip solar dark printQuoteBar",
    "cantrip contrast light printQuoteBar",
    "cantrip contrast dark printQuoteBar"
];

# same records a difference unless the two values agree.
func same(out as list of string, id as string, got as string, want as string) {
    def result as list of string init $out;
    if (strings.lower($got) != strings.lower($want)) {
        $result[] = $id + " (deck " + $got + ", app " + $want + ")";
    }
    return $result;
}

# missing lists the deck's palette and code rows for one mode that grimoire's
# stylesheet does not carry.
func missing(sheet as string, t as model.Theme, mode as string) {
    def rows as list of string init css.paletteRows($t.light, "gr");
    def syn as list of string init css.syntaxRows($t.syntaxLight, "gr");
    if ($mode == "dark") {
        $rows = css.paletteRows($t.dark, "gr");
        $syn = css.syntaxRows($t.syntaxDark, "gr");
    }
    for (def row in $syn) {
        $rows[] = $row;
    }
    def out as list of string;
    for (def row in $rows) {
        if (not strings.contains($sheet, $row + ";")) {
            $out[] = $row;
        }
    }
    return $out;
}

# grimoire compares every grimoire theme.
func grimoire() {
    def out as list of string;
    for (def g in gtheme.all()) {
        def t as model.Theme init themes.byName($g.name);
        def id as string init "grimoire " + $g.name;
        $out = same($out, $id + " label", $t.label, $g.label);
        $out = same($out, $id + " description", $t.description, $g.description);
        $out = same($out, $id + " radius", "{$t.radius}", "{$g.radius}");
        $out = same($out, $id + " contentWidth", "{$t.contentWidth}", "{$g.contentWidth}");
        def web as model.Resolved init themes.forLayer($t, "web");
        $out = same($out, $id + " fontBody", $web.fontBody, $g.fontBody);
        $out = same($out, $id + " fontHeading", $web.fontHeading, $g.fontHeading);
        $out = same($out, $id + " fontMono", $web.fontMono, $g.fontMono);
        def sheet as string init gpalette.stylesheet($g);
        for (def mode in ["light", "dark"]) {
            for (def row in missing($sheet, $t, $mode)) {
                $out[] = $id + " " + $mode + " " + $row + " (not in grimoire's stylesheet)";
            }
        }
    }
    return $out;
}

# cantripSyntax compares cantrip's token colours with the deck's.
func cantripSyntax(
    out as list of string,
    id as string,
    got as model.Syntax,
    want as ctheme.Syntax) {
    def result as list of string init $out;
    $result = same($result, $id + " comment", $got.comment, $want.comment);
    $result = same($result, $id + " keyword", $got.keyword, $want.keyword);
    $result = same($result, $id + " type", $got.typeName, $want.typeName);
    $result = same($result, $id + " literal", $got.literal, $want.literal);
    $result = same($result, $id + " string", $got.quoted, $want.quoted);
    $result = same($result, $id + " number", $got.number, $want.number);
    $result = same($result, $id + " variable", $got.variable, $want.variable);
    $result = same($result, $id + " symbol", $got.symbol, $want.symbol);
    $result = same($result, $id + " builtin", $got.builtin, $want.builtin);
    $result = same($result, $id + " title", $got.title, $want.title);
    return $result;
}

# cantrip compares every cantrip theme, mode by mode.
func cantrip() {
    def out as list of string;
    for (def c in ctheme.all()) {
        def t as model.Theme init themes.byName($c.name);
        def mode as string init "light";
        def p as model.Palette init $t.light;
        if ($c.dark) {
            $mode = "dark";
            $p = $t.dark;
        }
        def id as string init "cantrip " + $c.name + " " + $mode;
        $out = same($out, $id + " background", $p.bg, $c.background);
        $out = same($out, $id + " foreground", $p.text, $c.foreground);
        $out = same($out, $id + " heading", $p.heading, $c.heading);
        $out = same($out, $id + " accent", $p.accent, $c.accent);
        $out = same($out, $id + " muted", $p.muted, $c.muted);
        $out = same($out, $id + " codeBg", $p.codeBg, $c.codeBg);
        $out = same($out, $id + " codeFg", $p.codeText, $c.codeFg);
        $out = same($out, $id + " quoteBar", $p.border, $c.quoteBar);
        $out = same($out, $id + " radius", "{$t.radius}", "{$c.radius}");
        def slides as model.Resolved init themes.forLayer($t, "slides");
        $out = same($out, $id + " bodyFont", $slides.fontBody, $c.bodyFont);
        $out = same($out, $id + " headingFont", $slides.fontHeading, $c.headingFont);
        $out = same($out, $id + " monoFont", $slides.fontMono, $c.monoFont);
        def screen as model.Syntax init $slides.syntaxLight;
        if ($c.dark) {
            $screen = $slides.syntaxDark;
        }
        $out = cantripSyntax($out, $id + " syntax", $screen, ctheme.syntax($c));
        def printed as model.Resolved init themes.forLayer($t, "print");
        $out = same($out, $id + " printCodeBg", $printed.light.codeBg, $c.printCodeBg);
        $out = same($out, $id + " printQuoteBar", $printed.light.accent, $c.printQuoteBar);
        $out = cantripSyntax(
            $out,
            $id + " printSyntax",
            $printed.syntaxLight,
            ctheme.printSyntax($c));
    }
    return $out;
}

def unexpected as list of string;
def found as list of string;
for (def diff in grimoire()) {
    $unexpected[] = $diff;
}
for (def diff in cantrip()) {
    def known as bool init false;
    for (def e in EXPECTED) {
        if (strings.startsWith($diff, $e + " ")) {
            $known = true;
            $found[] = $e;
        }
    }
    if ($known) {
        io.printf("expected: %s\n", $diff);
    } else {
        $unexpected[] = $diff;
    }
}
for (def e in EXPECTED) {
    if (not lists.contains($found, $e)) {
        $unexpected[] = $e + " (listed as expected, but the values agree: remove it)";
    }
}
for (def diff in $unexpected) {
    io.printf("DIFFERS: %s\n", $diff);
}
if (len($unexpected) > 0) {
    exit 1;
}
io.printf(
    "the deck agrees with grimoire's %d and cantrip's %d themes\n",
    len(gtheme.all()),
    len(ctheme.names()));
