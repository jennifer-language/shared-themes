# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * White-box tests for `model.j`, run by `jennifer test src/model_test.j`.
 * @module model_test
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use testing;

# sample is a palette whose every slot holds its own name.
func sample() {
    return palette(
        "bg",
        "surface",
        "surfaceAlt",
        "border",
        "text",
        "muted",
        "heading",
        "accent",
        "accentHover",
        "onAccent",
        "codeText",
        "codeBg",
        "selection",
        "shadow");
}

# kind runs a setter that must refuse a name and returns the error's kind.
func refusedKind(which as string) {
    try {
        match ($which) {
            when "slot" { slotOf(sample(), "colour"); }
            when "token" { tokenOf(syntax("a", "b", "c", "d", "e", "f", "g", "h", "i", "j"), "s"); }
            else { fontOf(fonts("sans", "sans", "mono"), "code"); }
        }
    } catch (e) {
        return $e.kind;
    }
    return "";
}

func testThePaletteBuilderKeepsTheOrder() {
    for (def slot in SLOTS) {
        testing.assertEqual(slotOf(sample(), $slot), $slot);
    }
}

func testEverySlotCanBeSet() {
    for (def slot in SLOTS) {
        testing.assertEqual(slotOf(withSlot(sample(), $slot, "#123456"), $slot), "#123456");
    }
}

func testEveryTokenReadsAndSetsByItsShortName() {
    def s as Syntax init syntax("a", "b", "c", "d", "e", "f", "g", "h", "i", "j");
    testing.assertEqual(tokenOf($s, "type"), "c");
    testing.assertEqual(tokenOf($s, "string"), "e");
    for (def token in SYNTAX_TOKENS) {
        testing.assertEqual(tokenOf(withToken($s, $token, "#000"), $token), "#000");
    }
}

func testFontSlotsAndRoles() {
    def f as Fonts init withFont(fonts("sans", "serif", "mono"), "body", "Archivo, sans-serif");
    testing.assertEqual(fontOf($f, "body"), "Archivo, sans-serif");
    testing.assertEqual(fontOf($f, "heading"), "serif");
    testing.assertTrue(isRole("serif"));
    testing.assertFalse(isRole("Archivo, sans-serif"));
}

func testUnknownNamesAreRefused() {
    testing.assertEqual(refusedKind("slot"), "theme");
    testing.assertEqual(refusedKind("token"), "theme");
    testing.assertEqual(refusedKind("font"), "theme");
}
