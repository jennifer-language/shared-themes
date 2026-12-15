# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * White-box tests for `themefile.j`, run by `jennifer test
 * src/themefile_test.j` from the repository root (the Jennifer fixture is
 * read relative to it).
 *
 * The fixture is the official Jennifer docs theme
 * (`jennifer/site/grimoire-theme/`, MIT), the one house theme in use: every
 * file grimoire accepts must load unchanged.
 * @module themefile_test
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use testing;
use os;

def const JENNIFER as string init "tests/fixtures/jennifer/jennifer.toml";

# themeDir writes a theme file, and any other files, into a fresh directory.
func themeDir(files as map of string to string) {
    def dir as string init fs.makeTempDir(os.tempDir(), "shared-themes-");
    for (def name in $files) {
        def target as string init path.join($dir, $name);
        fs.mkdirAll(path.dir($target));
        fs.writeString($target, $files[$name]);
    }
    return $dir;
}

# loadText writes one theme file and loads it, extending nordic by default.
func loadText(text as string) {
    def dir as string init themeDir({"t.toml": $text});
    return load(path.join($dir, "t.toml"), "nordic");
}

# refusal loads a theme file that must be refused and returns the message.
func refusal(text as string) {
    try {
        loadText($text);
    } catch (e) {
        testing.assertEqual($e.kind, "theme");
        return $e.message;
    }
    testing.assertTrue(false);
    return "";
}

func testIsFileIsTheExtension() {
    testing.assertTrue(isFile("theme/house.toml"));
    testing.assertFalse(isFile("nordic"));
}

func testTheJenniferThemeLoadsAsGrimoireReadsIt() {
    def l as Loaded init load(JENNIFER, "grimoire");
    testing.assertEqual($l.theme.name, "jennifer");
    testing.assertEqual($l.theme.label, "Jennifer");
    testing.assertEqual($l.theme.radius, 4);
    testing.assertEqual($l.theme.contentWidth, 800);
    testing.assertEqual($l.theme.light.accent, "#c2410c");
    testing.assertEqual($l.theme.dark.border, "rgba(238, 242, 232, 0.10)");
    testing.assertTrue(strings.startsWith($l.theme.fonts.body, '"Archivo"'));
    testing.assertEqual($l.stylesheet, "jennifer.css");
    testing.assertEqual(
        $l.files,
        ["fonts/archivo-variable.woff2", "fonts/splinesansmono-variable.woff2"]);
    testing.assertEqual(extendsOf(JENNIFER), "carbon");
    # What it leaves out comes from carbon, not from the default base.
    def carbon as model.Theme init catalog.all()[4];
    testing.assertEqual($carbon.name, "carbon");
    testing.assertEqual($l.theme.syntaxLight, $carbon.syntaxLight);
    # Its literal stacks print by their generic family.
    def printed as model.Resolved init layer.forLayer($l.theme, "print");
    testing.assertEqual($printed.fontBody, "Helvetica");
    testing.assertEqual($printed.fontMono, "Courier");
}

func testAFileOverridesWhatItNamesAndKeepsTheRest() {
    def l as Loaded init loadText(
        "name = \"house\"\nradius = 2\n[light]\naccent = \"#aa0000\"\n" +
            "[fonts]\nheading = \"serif\"");
    testing.assertEqual($l.theme.name, "house");
    testing.assertEqual($l.theme.label, "house");
    testing.assertEqual($l.theme.radius, 2);
    testing.assertEqual($l.theme.light.accent, "#aa0000");
    testing.assertEqual($l.theme.light.bg, "#fbfcfd");
    testing.assertEqual($l.theme.fonts.heading, "serif");
    testing.assertEqual($l.theme.fonts.body, "sans");
    testing.assertEqual($l.stylesheet, "");
    testing.assertEqual($l.files, []);
}

func testWithoutExtendsTheDefaultBaseIsUsed() {
    def l as Loaded init loadText("label = \"House\"");
    testing.assertEqual($l.theme.light.bg, "#fbfcfd");
    testing.assertContains(
        refusal("extends = \"nord\""),
        "extends nord, which is not a shipped theme");
}

func testCodeColours() {
    def l as Loaded init loadText(
        "[syntax.light]\nkeyword = \"#c2410c\"\n[syntax.dark]\ntype = \"#e9c06a\"");
    testing.assertEqual($l.theme.syntaxLight.keyword, "#c2410c");
    testing.assertEqual($l.theme.syntaxDark.typeName, "#e9c06a");
    testing.assertContains(
        refusal("[syntax.light]\nkeyword = \"rgba(0, 0, 0, 0.5)\""),
        "must be #rgb or #rrggbb");
    testing.assertContains(
        refusal("[syntax.dim]\nkeyword = \"#000\""),
        "unknown key dim in [syntax]");
    testing.assertContains(
        refusal("[syntax.light]\nstr = \"#000\""),
        "unknown key str in [syntax.light]");
}

func testLayerTablesBecomeOverrides() {
    def l as Loaded init loadText(
        "[print.light]\ncodeBg = \"#ffffff\"\n[slides.fonts]\nbody = \"serif\"\n" +
            "[web.syntax.dark]\nkeyword = \"#ffffff\"");
    testing.assertEqual($l.theme.overrides["print.light.codeBg"], "#ffffff");
    testing.assertEqual($l.theme.overrides["slides.fonts.body"], "serif");
    testing.assertEqual($l.theme.overrides["web.syntax.dark.keyword"], "#ffffff");
    testing.assertEqual(layer.forLayer($l.theme, "print").light.codeBg, "#ffffff");
    testing.assertEqual(layer.forLayer($l.theme, "web").light.codeBg, "#edf1f5");
    testing.assertContains(refusal("[print]\nradius = 2"), "unknown key radius in [print]");
}

func testStylesheetsPerLayer() {
    def dir as string init themeDir({
        "t.toml": "stylesheet = \"all.css\"\n[web]\nstylesheet = \"web.css\"",
        "all.css": "",
        "web.css": ""
    });
    def l as Loaded init load(path.join($dir, "t.toml"), "nordic");
    testing.assertEqual(stylesheetFor($l, "web"), "web.css");
    testing.assertEqual(stylesheetFor($l, "slides"), "all.css");
}

func testFontFaces() {
    def dir as string init themeDir({
        "t.toml": "[[font]]\nfamily = \"Archivo\"\nfile = \"fonts/a.woff2\"\n" +
            "weight = \"100 900\"\n" +
            "[fonts]\nbody = '\"Archivo\", sans-serif'",
        "fonts/a.woff2": ""
    });
    def l as Loaded init load(path.join($dir, "t.toml"), "nordic");
    testing.assertEqual(len($l.faces), 1);
    testing.assertEqual($l.faces[0].family, "Archivo");
    testing.assertEqual($l.faces[0].weight, "100 900");
    testing.assertEqual($l.faces[0].style, "normal");
    testing.assertEqual($l.files, ["fonts/a.woff2"]);
    testing.assertContains(
        refusal("[[font]]\nfamily = \"A\"\nfile = \"a.svg\""),
        "font.file must be one of");
    testing.assertContains(
        refusal("[[font]]\nfamily = \"A\"\nfile = \"a.woff2\""),
        "is not a file next to the theme");
    testing.assertContains(
        refusal("[[font]]\nfamily = \"A\\\\\"\nfile = \"a.woff2\""),
        "without quotes");
}

func testAMissingFileIsRefused() {
    def kind as string init "";
    try {
        load("/nonexistent/t.toml", "nordic");
    } catch (e) {
        $kind = $e.kind;
        testing.assertContains($e.message, "no such theme file");
    }
    testing.assertEqual($kind, "theme");
}

func testUnknownKeysAreRefused() {
    testing.assertContains(refusal("colour = \"#000\""), "unknown key colour; known:");
    testing.assertContains(
        refusal("[light]\naccnet = \"#000000\""),
        "unknown key accnet in [light]");
    testing.assertContains(refusal("[fonts]\nserif = \"x\""), "unknown key serif in [fonts]");
}

func testBadValuesAreRefused() {
    testing.assertContains(refusal("[dark]\nbg = \"red\""), "dark.bg is not a colour");
    testing.assertContains(refusal("[dark]\nbg = 3"), "dark.bg must be a colour string");
    testing.assertContains(refusal("radius = 999"), "radius must be from 0 to 64");
    testing.assertContains(refusal('radius = "4"'), "radius must be an integer");
    testing.assertContains(refusal('[fonts]' + "\n" + 'body = "x; } a { b"'), "may not contain");
    testing.assertContains(refusal("[fonts]\nbody = \"\""), "may not be empty");
    testing.assertContains(refusal("this is not toml ["), "not a TOML document");
}

# A PDF writer reads these slots as #rrggbb; anything else would print grey.
# A file may keep a screen value in another form by setting [print.light].
func testPrintedSlotsMustBeSixDigitHex() {
    testing.assertContains(refusal("[light]\naccent = \"#c41\""), "light.accent must be #rrggbb");
    testing.assertContains(
        refusal("[light]\nborder = \"rgba(0, 0, 0, 0.1)\""),
        "light.border must be #rrggbb");
    def l as Loaded init loadText(
        "[light]\nborder = \"rgba(0, 0, 0, 0.1)\"\n[print.light]\nborder = \"#d3dde7\"");
    testing.assertEqual($l.theme.light.border, "rgba(0, 0, 0, 0.1)");
    testing.assertEqual(loadText("[dark]\naccent = \"#c41\"").theme.dark.accent, "#c41");
}

func testPathsMustStayInsideTheThemesDirectory() {
    testing.assertContains(refusal("stylesheet = \"../x.css\""), "must be a path inside");
    testing.assertContains(refusal("stylesheet = \"/etc/x.css\""), "must be a path inside");
    testing.assertContains(refusal("files = [\"x.woff2\"]"), "is not a file next to the theme");
    testing.assertContains(refusal("files = \"x.woff2\""), "files must be a list of paths");
}

# What a theme page offers as a starting point must load back to the theme.
func testAHouseFileLoadsBackToItsTheme() {
    for (def t in catalog.all()) {
        def dir as string init themeDir({"house.toml": houseFile($t, "p", "f")});
        def back as model.Theme init load(path.join($dir, "house.toml"), "grimoire").theme;
        testing.assertEqual($back.name, "house");
        testing.assertEqual($back.light, $t.light);
        testing.assertEqual($back.dark, $t.dark);
        testing.assertEqual($back.syntaxLight, $t.syntaxLight);
        testing.assertEqual($back.syntaxDark, $t.syntaxDark);
        testing.assertEqual($back.fonts, $t.fonts);
        testing.assertEqual($back.radius, $t.radius);
        testing.assertEqual($back.contentWidth, $t.contentWidth);
        testing.assertEqual($back.overrides, $t.overrides);
    }
}
