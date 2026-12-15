#!/usr/bin/env -S jennifer run
# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * Check that the deck still agrees with the themes grimoire carries today,
 * until grimoire migrates to the deck (then this script goes). cantrip took
 * its themes from the deck on 2026-12-16; its half of this check went then.
 *
 * Reads grimoire from its checkout in the workspace (`../../apps/grimoire`
 * from the repository root), so `tools/check.sh` runs it only when that is
 * there; CI does not check it out. It compares every value of grimoire's
 * eleven themes, and checks that grimoire's stylesheet carries the deck's
 * palette rows and the deck's code colours before adjustment.
 *
 * Usage: `jennifer run tools/agree.j` from the repository root.
 * @module agree
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use io;
use strings;

import "../src/themes.j" as themes;
import "../src/model.j" as model;
import "../src/css.j" as css;
import "../../../apps/grimoire/src/theme.j" as gtheme;
import "../../../apps/grimoire/src/palette.j" as gpalette;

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

def unexpected as list of string init grimoire();
for (def diff in $unexpected) {
    io.printf("DIFFERS: %s\n", $diff);
}
if (len($unexpected) > 0) {
    exit 1;
}
io.printf("the deck agrees with grimoire's %d themes\n", len(gtheme.all()));
