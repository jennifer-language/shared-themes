# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * White-box tests for `css.j`, run by `jennifer test src/css_test.j`.
 *
 * The property names are a contract: grimoire documents `--gr-syn-*` and
 * `--gr-adm-*` as override points, and every app's stylesheet reads them. The
 * names are pinned here as grimoire writes them today.
 * @module css_test
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use testing;

import "./layer.j" as layer;
import "./catalog/nordic.j" as nordic;

# names is the property name of each row.
func names(rows as list of string) {
    def out as list of string;
    for (def row in $rows) {
        $out[] = strings.split($row, ":")[0];
    }
    return $out;
}

func testPropertyNames() {
    testing.assertEqual(property("gr", "bg"), "--gr-bg");
    testing.assertEqual(property("", "bg"), "--bg");
    testing.assertEqual(slotName("surfaceAlt"), "surface-alt");
    testing.assertEqual(slotName("onAccent"), "on-accent");
    testing.assertEqual(slotName("bg"), "bg");
}

func testPaletteRowsAreGrimoiresNames() {
    testing.assertEqual(
        names(paletteRows(nordic.theme().light, "gr")),
        [
            "--gr-bg",
            "--gr-surface",
            "--gr-surface-alt",
            "--gr-border",
            "--gr-text",
            "--gr-muted",
            "--gr-heading",
            "--gr-accent",
            "--gr-accent-hover",
            "--gr-on-accent",
            "--gr-code-text",
            "--gr-code-bg",
            "--gr-selection",
            "--gr-shadow"
        ]);
    testing.assertEqual(paletteRows(nordic.theme().light, "gr")[0], "--gr-bg: #fbfcfd");
}

func testSyntaxAndAdmonitionRowsAreGrimoiresNames() {
    testing.assertEqual(
        names(syntaxRows(nordic.theme().syntaxLight, "gr")),
        [
            "--gr-syn-comment",
            "--gr-syn-keyword",
            "--gr-syn-type",
            "--gr-syn-literal",
            "--gr-syn-string",
            "--gr-syn-number",
            "--gr-syn-variable",
            "--gr-syn-symbol",
            "--gr-syn-builtin",
            "--gr-syn-title"
        ]);
    def adm as list of string init names(admonitionRows(false, "gr"));
    testing.assertEqual(len($adm), 10);
    testing.assertEqual($adm[0], "--gr-adm-note");
    testing.assertEqual($adm[1], "--gr-adm-note-fill");
    testing.assertEqual(names(admonitionRows(true, "gr")), $adm);
}

func testBlockIndentsAndTerminates() {
    testing.assertEqual(block(["--a: 1", "--b: 2"], "  "), "  --a: 1;\n  --b: 2;");
    testing.assertEqual(block([], "  "), "");
}

# grimoire selects a mode with data-theme and follows the system without it.
func testStylesheetWithoutAnAutoValue() {
    def out as string init stylesheet(
        layer.forLayer(nordic.theme(), "web"),
        CssOptions{prefix: "gr", attribute: "data-theme", autoValue: ""});
    testing.assertContains($out, ':root:not([data-theme="light"]) {');
    testing.assertContains($out, ':root[data-theme="dark"] {');
    testing.assertContains($out, ':root[data-theme="light"] {');
    testing.assertContains($out, "    --gr-font-mono: ui-monospace");
    testing.assertContains($out, "    --gr-radius: 6px;");
    testing.assertContains($out, "        --gr-bg: #2e3440;");
}

# cantrip writes data-mode="auto" to follow the system.
func testStylesheetWithAnAutoValue() {
    def out as string init stylesheet(
        layer.forLayer(nordic.theme(), "slides"),
        CssOptions{prefix: "", attribute: "data-mode", autoValue: "auto"});
    testing.assertContains($out, ':root[data-mode="auto"] {');
    testing.assertContains($out, "--font-body: Inter");
    testing.assertFalse(strings.contains($out, ":not("));
}

# Both schemes define the same properties, so nothing reading them has to know
# which mode is active.
func testBothSchemesDefineTheSameProperties() {
    def r as model.Resolved init layer.forLayer(nordic.theme(), "web");
    testing.assertEqual(names(schemeRows($r, false, "gr")), names(schemeRows($r, true, "gr")));
}

func testFontFaces() {
    def out as string init fontFaces(
        [
            model.FontFace{
                family: "Archivo",
                file: "fonts/archivo.woff2",
                weight: "100 900",
                stretch: "",
                style: "normal"
            }
        ],
        "assets/");
    testing.assertContains($out, '  font-family: "Archivo";');
    testing.assertContains($out, '  src: url("assets/fonts/archivo.woff2") format("woff2");');
    testing.assertContains($out, "  font-weight: 100 900;");
    testing.assertFalse(strings.contains($out, "font-stretch"));
    testing.assertContains($out, "  font-display: optional;");
    testing.assertEqual(fontFaces([], ""), "");
}
