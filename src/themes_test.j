# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * White-box tests for `themes.j`, the entry module, run by `jennifer test
 * src/themes_test.j` from the repository root.
 * @module themes_test
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use testing;

func testNamesAreSortedAndComplete() {
    testing.assertEqual(len(names()), len(all()));
    testing.assertEqual(names(), lists.sort(names()));
    testing.assertTrue(has("sixtyfour"));
    testing.assertFalse(has("midnight"));
}

func testByNameFindsEveryThemeAndRefusesTheRest() {
    for (def name in names()) {
        testing.assertEqual(byName($name).name, $name);
    }
    def message as string init "";
    try {
        byName("midnight");
    } catch (e) {
        testing.assertEqual($e.kind, "theme");
        $message = $e.message;
    }
    testing.assertContains($message, "unknown theme \"midnight\"; known: brass, carbon");
}

func testResolveANameOrAFile() {
    def shipped as themefile.Loaded init resolve("ivy", "grimoire");
    testing.assertEqual($shipped.theme.name, "ivy");
    testing.assertEqual($shipped.files, []);
    def file as themefile.Loaded init resolve("tests/fixtures/jennifer/jennifer.toml", "grimoire");
    testing.assertEqual($file.theme.name, "jennifer");
    testing.assertEqual($file.stylesheet, "jennifer.css");
}

func testForLayerIsTheLayerModules() {
    testing.assertEqual(forLayer(byName("ivy"), "print").fontBody, "Times-Roman");
}

func testSiteAddresses() {
    testing.assertTrue(strings.endsWith(SITE, "/"));
    testing.assertEqual(pageUrl("nordic"), SITE + "themes/nordic.html");
}

func testCatalogLinesStartWithTheNameAndAreSorted() {
    def lines as list of string init catalogLines();
    testing.assertEqual(len($lines), len(all()));
    testing.assertEqual($lines, lists.sort($lines));
    testing.assertTrue(strings.startsWith($lines[0], "brass - Brass: "));
}

func testOfficeFontIsTheLayers() {
    testing.assertEqual(officeFont("Times-Roman"), "Times New Roman");
}
