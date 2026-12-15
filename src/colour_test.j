# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * White-box tests for `colour.j`, run by `jennifer test src/colour_test.j`.
 *
 * `tint` and `mix` round differently on purpose (grimoire floors, cantrip
 * rounds), so both are pinned to the values the apps produce today.
 * @module colour_test
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use testing;

func testColourNotations() {
    for (def ok in [
        "#fff",
        "#ffff",
        "#a1b2c3",
        "#a1b2c3d4",
        "rgb(1, 2, 3)",
        "rgba(0, 0, 0, 0.5)",
        "hsl(120deg 50% 50%)"
    ]) {
        testing.assertTrue(isColour($ok));
    }
    for (def no in ["red", "#ff", "#ggg", "rgb(1, 2, 3); x", "url(x)", ""]) {
        testing.assertFalse(isColour($no));
    }
}

func testHexForms() {
    testing.assertTrue(isHex6("#A1b2C3"));
    testing.assertFalse(isHex6("#abc"));
    testing.assertTrue(isOpaqueHex("#abc"));
    testing.assertTrue(isOpaqueHex("#aabbcc"));
    testing.assertFalse(isOpaqueHex("#aabbccdd"));
    testing.assertFalse(isOpaqueHex("rgba(0, 0, 0, 1)"));
}

func testParseReadsLongAndShortForms() {
    testing.assertEqual(parse("#ff8000"), Rgb{r: 255, g: 128, b: 0});
    testing.assertEqual(parse("#F80"), Rgb{r: 255, g: 136, b: 0});
    testing.assertEqual(parse(" #000000 "), Rgb{r: 0, g: 0, b: 0});
}

func testParseRefusesWhatHasNoSingleColour() {
    def kind as string init "";
    try {
        parse("rgba(0, 0, 0, 0.5)");
    } catch (e) {
        $kind = $e.kind;
    }
    testing.assertEqual($kind, "theme");
}

func testToHexIsLowerCaseAndPadded() {
    testing.assertEqual(toHex(Rgb{r: 10, g: 0, b: 255}), "#0a00ff");
    testing.assertEqual(toHex(parse("#ABCDEF")), "#abcdef");
}

# grimoire's heading bars: floor rounding toward white.
func testTintFloorsTowardWhite() {
    testing.assertEqual(tint(Rgb{r: 100, g: 0, b: 255}, 100), Rgb{r: 100, g: 0, b: 255});
    testing.assertEqual(tint(Rgb{r: 100, g: 0, b: 255}, 0), Rgb{r: 255, g: 255, b: 255});
    testing.assertEqual(tint(Rgb{r: 101, g: 0, b: 0}, 50), Rgb{r: 178, g: 127, b: 127});
    testing.assertEqual(tint(Rgb{r: 0, g: 0, b: 0}, 150), Rgb{r: 0, g: 0, b: 0});
}

# cantrip's legible colours: round-to-nearest toward a target.
func testMixRoundsToNearest() {
    def black as Rgb init Rgb{r: 0, g: 0, b: 0};
    testing.assertEqual(mix(Rgb{r: 101, g: 0, b: 0}, $black, 50), Rgb{r: 51, g: 0, b: 0});
    testing.assertEqual(mix(Rgb{r: 255, g: 255, b: 255}, $black, 95), Rgb{r: 242, g: 242, b: 242});
}

func testContrastIsWcag() {
    testing.assertEqual(contrast("#000000", "#ffffff"), 21.0);
    testing.assertEqual(contrast("#ffffff", "#000000"), 21.0);
    testing.assertEqual(contrast("#777777", "#777777"), 1.0);
    def r as float init contrast("#767676", "#ffffff");
    testing.assertTrue($r > 4.5 and $r < 4.6);
}

func testLegibleKeepsAColourThatAlreadyReads() {
    testing.assertEqual(legible("#000000", "#ffffff", 4.5), "#000000");
}

# The values cantrip draws today: One Light's comment grey on plain's code shade.
func testLegibleDarkensOnLightAndLightensOnDark() {
    def light as string init legible("#9aa0a6", "#f4f5f7", 4.5);
    testing.assertTrue(contrast($light, "#f4f5f7") >= 4.5);
    testing.assertTrue(luminance($light) < luminance("#9aa0a6"));
    def dark as string init legible("#7f848e", "#1b1f2a", 4.5);
    testing.assertTrue(contrast($dark, "#1b1f2a") >= 4.5);
    testing.assertTrue(luminance($dark) > luminance("#7f848e"));
}

func testLegibleSyntaxReachesTheMinimumForEveryToken() {
    def s as model.Syntax init legibleSyntax(
        model.syntax(
            "#9aa0a6",
            "#a626a4",
            "#0184bc",
            "#986801",
            "#50a14f",
            "#986801",
            "#e45649",
            "#b26a00",
            "#c18401",
            "#4078f2"),
        "#ece2c8",
        7.0);
    for (def token in model.SYNTAX_TOKENS) {
        testing.assertTrue(contrast(model.tokenOf($s, $token), "#ece2c8") >= 7.0);
    }
}
