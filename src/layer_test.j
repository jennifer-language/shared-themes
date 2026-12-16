# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * White-box tests for `layer.j`, run by `jennifer test src/layer_test.j`.
 * @module layer_test
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use testing;

import "./catalog/nordic.j" as nordic;
import "./catalog/contrast.j" as contrast;

func testRolesMapPerLayer() {
    testing.assertTrue(strings.startsWith(roleFont("web", "sans"), "ui-sans-serif"));
    testing.assertTrue(strings.startsWith(roleFont("slides", "sans"), "Inter"));
    testing.assertEqual(roleFont("print", "sans"), "Helvetica");
    testing.assertEqual(roleFont("print", "serif"), "Times-Roman");
    testing.assertEqual(roleFont("print", "mono"), "Courier");
}

# Every CSS stack ends in a generic family, so a host with none of the named
# faces still renders the intended shape.
# Every font `print` gives has a word-processor name, and nothing else does.
func testEveryPrintFontHasAnOfficeName() {
    testing.assertEqual(officeFont("Helvetica"), "Arial");
    testing.assertEqual(officeFont("Times-Roman"), "Times New Roman");
    testing.assertEqual(officeFont("Courier"), "Courier New");
    for (def role in model.ROLES) {
        testing.assertTrue(officeFont(roleFont("print", $role)) != "");
    }
    try {
        officeFont("Arial");
        testing.assertTrue(false);
    } catch (e) {
        testing.assertEqual($e.kind, "theme");
        testing.assertContains($e.message, "not a print font");
    }
}

func testEveryStackEndsInItsGenericFamily() {
    for (def name in ["web", "slides"]) {
        for (def role in model.ROLES) {
            testing.assertEqual(roleOfStack(roleFont($name, $role)), $role);
        }
    }
}

func testALiteralStackPrintsByItsGenericFamily() {
    testing.assertEqual(roleOfStack('"Archivo", Arial, sans-serif'), "sans");
    testing.assertEqual(roleOfStack("Iowan, serif"), "serif");
    testing.assertEqual(roleOfStack('"Spline Sans Mono", monospace'), "mono");
    testing.assertEqual(roleOfStack("Comic Sans MS"), "sans");
    testing.assertEqual(fontFor("print", "Iowan, serif"), "Times-Roman");
    testing.assertEqual(fontFor("web", "Iowan, serif"), "Iowan, serif");
}

func testOverridePaths() {
    for (def ok in [
        "light.bg",
        "dark.codeBg",
        "fonts.body",
        "syntax.light.string",
        "syntax.dark.type"
    ]) {
        testing.assertTrue(isOverridePath($ok));
    }
    for (def no in [
        "light",
        "light.colour",
        "fonts.code",
        "syntax.light",
        "syntax.dim.type",
        "radius"
    ]) {
        testing.assertFalse(isOverridePath($no));
    }
}

func testPrintIsTheLightSchemeTwice() {
    def r as model.Resolved init forLayer(nordic.theme(), "print");
    testing.assertEqual($r.dark, $r.light);
    testing.assertEqual($r.light.bg, nordic.theme().light.bg);
    testing.assertEqual($r.syntaxDark, $r.syntaxLight);
}

func testOverridesApplyToTheirLayerOnly() {
    def t as model.Theme init contrast.theme();
    testing.assertEqual(forLayer($t, "print").light.codeBg, "#f0f0f0");
    testing.assertEqual(forLayer($t, "web").light.codeBg, $t.light.codeBg);
    $t.overrides["slides.fonts.heading"] = "serif";
    $t.overrides["web.syntax.dark.keyword"] = "#ffffff";
    testing.assertEqual(forLayer($t, "slides").fontHeading, roleFont("slides", "serif"));
    testing.assertEqual(forLayer($t, "web").fontHeading, roleFont("web", "sans"));
    testing.assertEqual(forLayer($t, "web").syntaxDark.keyword, "#ffffff");
}

func testAMalformedOverrideIsRefused() {
    def t as model.Theme init nordic.theme();
    $t.overrides["web.light.colour"] = "#000000";
    def kind as string init "";
    try {
        forLayer($t, "web");
    } catch (e) {
        $kind = $e.kind;
    }
    testing.assertEqual($kind, "theme");
}

func testAnUnknownLayerIsRefused() {
    def kind as string init "";
    try {
        forLayer(nordic.theme(), "screen");
    } catch (e) {
        $kind = $e.kind;
    }
    testing.assertEqual($kind, "theme");
}

# cantrip has always drawn code this way; the default pair is under AA on
# nordic's light code shade without it.
func testCodeColoursAreMadeLegible() {
    def t as model.Theme init nordic.theme();
    testing.assertTrue(colour.contrast($t.syntaxLight.comment, $t.light.codeBg) < model.AA);
    def r as model.Resolved init forLayer($t, "web");
    testing.assertTrue(colour.contrast($r.syntaxLight.comment, $r.light.codeBg) >= model.AA);
    testing.assertEqual($r.syntaxDark.typeName, $t.syntaxDark.typeName);
}
