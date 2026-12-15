#!/usr/bin/env -S jennifer run
# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * Build the themes site: static HTML generated from the catalogue, published
 * with GitHub Pages at `themes.SITE`.
 *
 * - `index.html`: every theme as a card;
 * - `themes/<name>.html`: one theme, laid out like the press kit's "Colours
 *   and type": swatches with copy buttons, code colours, fonts per layer,
 *   contrast, screenshots from the apps, how to use it, and the theme as a
 *   theme file to start a house theme from (`themes/<name>.toml`);
 * - `format.html`: the theme-file format; `guide.html`: writing a house theme,
 *   with the Jennifer docs theme as the worked example.
 *
 * The site wears its own themes: every page loads one theme's stylesheet
 * (`assets/themes/<name>.css`, made by `css.stylesheet`) and its own rules in
 * `site/static/site.css` read only the custom properties. Screenshots are
 * committed under `site/screenshots/` (see `tools/screenshots.sh`) and copied
 * when present.
 *
 * Usage: `jennifer run tools/site.j [OUTDIR]` from the repository root
 * (default `build/site`).
 * @module site
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use io;
use os;
use fs;
use path;
use strings;
use lists;
use convert;
use math;

import "html.j" as html;
import "../src/themes.j" as themes;
import "../src/model.j" as model;
import "../src/css.j" as css;
import "../src/colour.j" as colour;
import "../src/layer.j" as layer;
import "../src/themefile.j" as themefile;

# The custom-property prefix the site's own stylesheet reads.
def const PREFIX as string init "st";

# The theme the index and the reference pages wear.
def const SITE_THEME as string init "jennifer";

# The apps whose screenshots a theme page shows, and the modes.
def const APPS as list of string init ["grimoire", "cantrip"];
def const MODES as list of string init ["light", "dark"];

# The themes each app's current release offers. Until an app takes its themes
# from this deck its own list applies; update it when the app migrates.
def const GRIMOIRE_THEMES as list of string init [
    "carbon",
    "ember",
    "grimoire",
    "ivy",
    "meridian",
    "nordic",
    "obsidian",
    "orchid",
    "sepia",
    "sixtyfour",
    "terminal"
];
def const CANTRIP_THEMES as list of string init [
    "carbon",
    "contrast",
    "ember",
    "grimoire",
    "ivy",
    "meridian",
    "nordic",
    "obsidian",
    "orchid",
    "plain",
    "sepia",
    "solar",
    "terminal"
];

# The text pairs the tests hold to a theme's minimum contrast.
def const PAIRS as list of string init [
    "text/bg",
    "muted/bg",
    "heading/bg",
    "accent/bg",
    "codeText/codeBg",
    "onAccent/accent"
];

# What each palette slot is for, as the swatches say it.
func roleOf(slot as string) {
    match ($slot) {
        when "bg" { return "page background"; }
        when "surface" { return "raised surfaces: sidebars, code blocks, cards"; }
        when "surfaceAlt" { return "hover and stripe fills"; }
        when "border" { return "hairlines, outlines, the rule down a quote"; }
        when "text" { return "body text"; }
        when "muted" { return "secondary text: captions, metadata"; }
        when "heading" { return "headings"; }
        when "accent" { return "links, the active item, focus rings"; }
        when "accentHover" { return "the accent under a pointer"; }
        when "onAccent" { return "text on an accent fill"; }
        when "codeText" { return "code text"; }
        when "codeBg" { return "code background"; }
        when "selection" { return "the text-selection highlight"; }
    }
    return "shadows, with their alpha";
}

# attr is one escaped attribute, with its leading space.
func attr(name as string, value as string) {
    return " " + $name + "=\"" + html.escape($value) + "\"";
}

# esc escapes text.
func esc(s as string) {
    return html.escape($s);
}

# ratio writes a contrast ratio with two decimals.
func ratio(r as float) {
    def text as string init convert.toString(math.round($r * 100.0) / 100.0);
    if (not strings.contains($text, ".")) {
        return $text + ".00";
    }
    if (len($text) - strings.indexOf($text, ".") == 2) {
        return $text + "0";
    }
    return $text;
}

# page wraps a body in the site's frame.
func page(title as string, theme as string, root as string, current as string, body as string) {
    def nav as list of string;
    for (def item in [
        ["index.html", "Themes"],
        ["format.html", "Theme files"],
        ["guide.html", "House theme guide"]
    ]) {
        def cls as string init "";
        if ($item[0] == $current) {
            $cls = attr("aria-current", "page");
        }
        $nav[] = "<a" + attr("href", $root + $item[0]) + $cls + ">" + esc($item[1]) + "</a>";
    }
    return "<!doctype html>\n<html lang=\"en\">\n<head>\n<meta charset=\"utf-8\">\n" +
        "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n" +
        "<title>" + esc($title) + "</title>\n" +
        "<link rel=\"stylesheet\" id=\"theme-css\"" +
        attr("href", $root + "assets/themes/" + $theme + ".css") + ">\n" +
        "<link rel=\"stylesheet\"" + attr("href", $root + "assets/site.css") + ">\n" +
        "<script defer" + attr("src", $root + "assets/site.js") + "></script>\n" +
        "</head>\n<body" + attr("data-root", $root) + ">\n" +
        "<header class=\"bar\"><a class=\"brand\"" + attr("href", $root + "index.html") +
        ">Jennifer themes</a><nav>" + strings.join($nav, "") + "</nav>" +
        "<div class=\"mode\" role=\"group\" aria-label=\"Colour mode\">" +
        "<button type=\"button\" data-mode=\"auto\">Auto</button>" +
        "<button type=\"button\" data-mode=\"light\">Light</button>" +
        "<button type=\"button\" data-mode=\"dark\">Dark</button></div></header>\n" +
        "<main>\n" + $body + "\n</main>\n" +
        "<footer>The shared themes of Jennifer's own apps: grimoire, cantrip and lore. " +
        "<a href=\"https://git.jennifer-lang.dev/jennifer-language/shared-themes\">Source</a>, " +
        "LGPL-3.0-only.</footer>\n</body>\n</html>\n";
}

# swatches is one palette as a list of colour swatches.
func swatches(p as model.Palette) {
    def out as list of string;
    $out[] = "<ul class=\"swatches\">";
    for (def slot in model.SLOTS) {
        def value as string init model.slotOf($p, $slot);
        $out[] = "<li class=\"swatch\"><span class=\"chip\"" +
            attr("style", "background: " + $value) +
            "></span><span class=\"swatch-name\">" + esc($slot) + "</span>" +
            "<code class=\"swatch-value\">" + esc($value) + "</code>" +
            "<button type=\"button\" class=\"copy\"" + attr("data-copy", $value) +
            ">copy</button>" +
            "<span class=\"swatch-role\">" + esc(roleOf($slot)) + " <code>" +
            esc(css.property("", css.slotName($slot))) + "</code></span></li>";
    }
    $out[] = "</ul>";
    return strings.join($out, "\n");
}

# The sample the code colours are shown on, as (token, text) pairs; "" is
# plain text.
func sample() {
    return [
        ["comment", "# Greet everyone on the list."],
        ["", "\n"],
        ["keyword", "use"],
        ["", " "],
        ["builtin", "io"],
        ["", ";\n\n"],
        ["keyword", "def"],
        ["", " names "],
        ["keyword", "as"],
        ["", " "],
        ["type", "list of string"],
        ["", " "],
        ["keyword", "init"],
        ["", " ["],
        ["string", "\"Ada\""],
        ["", ", "],
        ["string", "\"Grace\""],
        ["", "];\n"],
        ["keyword", "for"],
        ["", " ("],
        ["keyword", "def"],
        ["", " name "],
        ["keyword", "in"],
        ["", " "],
        ["variable", "$names"],
        ["", ") \{\n    "],
        ["builtin", "io"],
        ["", "."],
        ["title", "printf"],
        ["", "("],
        ["string", "\"%s, %d\\n\""],
        ["", ", "],
        ["variable", "$name"],
        ["", ", "],
        ["number", "42"],
        ["", ");\n\}\n"],
        ["literal", "true"],
        ["", " "],
        ["symbol", "MAX_RETRIES"],
        ["", "\n"]
    ];
}

# code shows the sample in one scheme's code colours.
func code(p as model.Palette, s as model.Syntax, mode as string) {
    def spans as list of string;
    for (def piece in sample()) {
        if ($piece[0] == "") {
            $spans[] = esc($piece[1]);
        } else {
            $spans[] = "<span" + attr("style", "color: " + model.tokenOf($s, $piece[0])) +
                attr("title", $piece[0]) + ">" + esc($piece[1]) + "</span>";
        }
    }
    return "<figure class=\"code\"><figcaption>" + esc($mode) + "</figcaption><pre" +
        attr("style", "background: " + $p.codeBg + "; color: " + $p.codeText) + "><code>" +
        strings.join($spans, "") + "</code></pre></figure>";
}

# tokens lists the code colours of one scheme.
func tokens(s as model.Syntax) {
    def out as list of string;
    $out[] = "<ul class=\"tokens\">";
    for (def token in model.SYNTAX_TOKENS) {
        def value as string init model.tokenOf($s, $token);
        $out[] = "<li><span class=\"chip small\"" + attr("style", "background: " + $value) +
            "></span><span>" + esc($token) + "</span> <code>" + esc($value) + "</code></li>";
    }
    $out[] = "</ul>";
    return strings.join($out, "\n");
}

# fonts is the font table: each slot's role and what each layer draws it with.
func fonts(t as model.Theme) {
    def out as list of string;
    $out[] = "<table class=\"fonts\"><thead><tr><th>Slot</th><th>Role</th><th>web</th>" +
        "<th>slides</th><th>print</th></tr></thead><tbody>";
    for (def slot in model.FONT_SLOTS) {
        def value as string init model.fontOf($t.fonts, $slot);
        def row as string init "<tr><th>" + esc($slot) + "</th><td>" + esc($value) + "</td>";
        for (def name in model.LAYERS) {
            def f as string init layer.fontFor($name, $value);
            if ($name == "print") {
                $row = $row + "<td><code>" + esc($f) + "</code></td>";
            } else {
                $row = $row + "<td><p class=\"font-sample\"" + attr("style", "font-family: " + $f) +
                    ">Sphinx of black quartz, judge my vow</p><code class=\"stack\">" + esc($f) +
                    "</code></td>";
            }
        }
        $out[] = $row + "</tr>";
    }
    $out[] = "</tbody></table>";
    return strings.join($out, "\n");
}

# lowest is the lowest contrast of a set of pairs in one palette, as
# [ratio, "fg on bg"], so a verdict can name the weakest pair.
func lowest(p as model.Palette, pairs as list of string) {
    def low as float init 22.0;
    def which as string init "";
    for (def pair in $pairs) {
        def parts as list of string init strings.split($pair, "/");
        def value as float init colour.contrast(
            model.slotOf($p, $parts[0]),
            model.slotOf($p, $parts[1]));
        if ($value < $low) {
            $low = $value;
            $which = $parts[0] + " on " + $parts[1];
        }
    }
    return [convert.toString($low), $which];
}

# meets is whether a palette keeps a set of pairs at a ratio.
func meets(p as model.Palette, pairs as list of string, minimum as float) {
    return convert.toFloat(lowest($p, $pairs)[0]) >= $minimum;
}

# level is the WCAG level a theme's colours meet as the web layer shows them,
# in both modes: "AAA", "AA", or "" when they fall short of AA.
func level(t as model.Theme) {
    def r as model.Resolved init themes.forLayer($t, "web");
    for (def p in [$r.light, $r.dark]) {
        if (not meets($p, PAIRS, model.AA) or not meets($p, ["accent/bg"], 3.0)) {
            return "";
        }
    }
    for (def p in [$r.light, $r.dark]) {
        if (not meets($p, PAIRS, model.AAA)) {
            return "AA";
        }
    }
    return "AAA";
}

# criterion is one success criterion's row: what it needs, and the result in
# each mode with the weakest pair. A level the theme does not claim (AAA for
# most) is reported as not met rather than as a failure.
func criterion(
    r as model.Resolved,
    sc as list of string,
    pairs as list of string,
    minimum as float,
    claimed as bool) {
    def row as string init "<tr><th>" + esc($sc[0]) + "</th><td>" + esc($sc[1]) + "</td><td>" +
        esc($sc[2]) + "</td>";
    for (def p in [$r.light, $r.dark]) {
        def low as list of string init lowest($p, $pairs);
        def mark as string init "pass";
        def label as string init "pass";
        if (convert.toFloat($low[0]) < $minimum) {
            $mark = "below";
            $label = "below";
            if (not $claimed) {
                $mark = "unclaimed";
                $label = "not met (not claimed)";
            }
        }
        $row = $row + "<td" + attr("class", $mark) + ">" + $label + "<br><span class=\"muted\">" +
            "lowest " + ratio(convert.toFloat($low[0])) + ":1, " + esc($low[1]) + "</span></td>";
    }
    return $row + "</tr>";
}

# pairTable is the measured contrast of every text pair, light and dark.
func pairTable(t as model.Theme, r as model.Resolved) {
    def out as list of string;
    $out[] = "<table class=\"contrast\"><thead><tr><th>Text on</th><th>light</th>" +
        "<th>dark</th></tr></thead><tbody>";
    for (def pair in PAIRS) {
        def parts as list of string init strings.split($pair, "/");
        def row as string init "<tr><th>" + esc($parts[0] + " on " + $parts[1]) + "</th>";
        for (def p in [$r.light, $r.dark]) {
            def value as float init colour.contrast(
                model.slotOf($p, $parts[0]),
                model.slotOf($p, $parts[1]));
            def mark as string init "pass";
            if ($value < $t.minContrast) {
                $mark = "below";
            }
            $row = $row + "<td" + attr("class", $mark) + ">" + ratio($value) + ":1 " + $mark +
                "</td>";
        }
        $out[] = $row + "</tr>";
    }
    $out[] = "</tbody></table>";
    return strings.join($out, "\n");
}

# wcag is the theme's accessibility section: a verdict, the WCAG 2.2 colour
# criteria in each mode, every text pair, and what the measurement covers.
func wcag(t as model.Theme) {
    def r as model.Resolved init themes.forLayer($t, "web");
    def got as string init level($t);
    def out as list of string;
    if ($got == "") {
        $out[] = "<p class=\"verdict below\"><strong>Does not fully meet WCAG 2.2 AA colour " +
            "contrast.</strong> The pairs marked below fall short; their values stay as the " +
            "apps show them until each one is decided.</p>";
    } else {
        $out[] = "<p class=\"verdict pass\"><strong>Meets WCAG 2.2 " + $got +
            " colour contrast</strong> in light and dark mode.</p>";
    }
    def code as string init "4.5:1 (AA)";
    if ($t.minContrast == model.AAA) {
        $code = "7:1 (AAA)";
    }
    $out[] = "<table class=\"wcag\"><thead><tr><th>Success criterion</th><th>Level</th>" +
        "<th>Needs</th><th>light</th><th>dark</th></tr></thead><tbody>";
    def aaa as bool init $t.minContrast == model.AAA;
    $out[] = criterion($r, ["1.4.3 Contrast (Minimum)", "AA", "text 4.5:1"], PAIRS, model.AA, true);
    $out[] = criterion(
        $r,
        ["1.4.6 Contrast (Enhanced)", "AAA", "text 7:1"],
        PAIRS,
        model.AAA,
        $aaa);
    $out[] = criterion(
        $r,
        ["1.4.11 Non-text Contrast", "AA", "accent 3:1: links, focus rings, the active item"],
        ["accent/bg"],
        3.0,
        true);
    $out[] = "</tbody></table>";
    $out[] = "<p>Code colours are adjusted to reach " + $code + " on the code background in " +
        "every layer, so highlighted code keeps the theme's level.</p>";
    $out[] = "<h3>Every text pair</h3>" + pairTable($t, $r);
    $out[] = "<p class=\"muted\">What this covers: the contrast of the theme's own colours, " +
        "measured as WCAG 2.2 defines it, every pair at the normal-text threshold (headings " +
        "would also pass at the large-text 3:1). A page's conformance also depends on the app " +
        "and the content: structure, text alternatives, keyboard use, and not telling things " +
        "apart by colour alone.</p>";
    return strings.join($out, "\n");
}

# badge is a theme's WCAG rating, the label at the foot of its card.
func badge(t as model.Theme) {
    def got as string init level($t);
    if ($got == "") {
        return "<span class=\"badge below\"" +
            attr("title", "Some text pairs fall short of WCAG 2.2 AA; see the theme page") +
            ">Below WCAG 2.2 AA</span>";
    }
    return "<span class=\"badge pass\"" +
        attr("title", "Meets WCAG 2.2 " + $got + " colour contrast in light and dark mode") +
        ">WCAG 2.2 " + $got + "</span>";
}

# shots is the screenshot gallery for one theme, from what is committed.
func shots(name as string, out as string) {
    def figures as list of string;
    for (def app in APPS) {
        for (def mode in MODES) {
            def file as string init $app + "/" + $name + "-" + $mode + ".png";
            def from as string init path.join("site/screenshots", $file);
            if (not fs.isFile($from)) {
                continue;
            }
            def target as string init path.join($out, "screenshots", $file);
            fs.mkdirAll(path.dir($target));
            fs.writeBytes($target, fs.readBytes($from));
            $figures[] = "<figure class=\"shot\"><a" + attr("href", "../screenshots/" + $file) +
                "><img loading=\"lazy\"" + attr("src", "../screenshots/" + $file) +
                attr("alt", $app + " in " + $name + ", " + $mode) + "></a><figcaption>" +
                esc($app + ", " + $mode) + "</figcaption></figure>";
        }
    }
    if (len($figures) == 0) {
        return "<p class=\"muted\">No screenshots yet: an app's pinned release does not " +
            "offer this " +
            "theme, or they have not been taken.</p>";
    }
    return "<div class=\"shots\">" + strings.join($figures, "\n") + "</div>" + taken();
}

# taken names the app releases the screenshots show, from VERSIONS.
func taken() {
    def file as string init "site/screenshots/VERSIONS";
    if (not fs.isFile($file)) {
        return "";
    }
    def parts as list of string;
    for (def line in strings.split(fs.readString($file), "\n")) {
        def words as list of string init strings.split(strings.trim($line), " ");
        if (len($words) == 2 and lists.contains(APPS, $words[0])) {
            $parts[] = $words[0] + " " + $words[1];
        }
    }
    return "<p class=\"muted\">Taken with " + esc(strings.join($parts, " and ")) + ".</p>";
}

# usage shows how each app names the theme.
func usage(name as string) {
    def out as list of string;
    $out[] = "<div class=\"use\">";
    $out[] = useCard(
        "grimoire",
        "grimoire.toml",
        "[html]\ntheme = \"" + $name + "\"",
        lists.contains(GRIMOIRE_THEMES, $name));
    $out[] = useCard(
        "cantrip",
        "the talk's front matter",
        "---\ntheme: " + $name + "\n---",
        lists.contains(CANTRIP_THEMES, $name));
    $out[] = useCard("lore", "lore.toml", "theme = \"" + $name + "\"", true);
    $out[] = "</div>";
    return strings.join($out, "\n");
}

# useCard is one app's snippet.
func useCard(app as string, where as string, snippet as string, available as bool) {
    def note as string init "";
    if (not $available) {
        $note = "<p class=\"muted\">Not in the current release; it comes when " + esc($app) +
            " takes its themes from this deck.</p>";
    }
    return "<article class=\"card\"><h3>" + esc($app) + "</h3><p>In " + esc($where) + ":</p>" +
        "<pre><code>" + esc($snippet) + "</code></pre>" + $note + "</article>";
}

# themePage is one theme's page.
func themePage(t as model.Theme, out as string) {
    def web as model.Resolved init themes.forLayer($t, "web");
    def b as list of string;
    $b[] = "<section class=\"hero\"><p class=\"eyebrow\">Theme</p><h1>" + esc($t.label) +
        " <code>" + esc($t.name) + "</code></h1><p class=\"lede\">" + esc($t.description) +
        "</p><p class=\"theme-foot\">" + badge($t) + "</p><p><a class=\"button\"" +
        attr("href", $t.name + ".toml") +
        attr("download", $t.name +
        ".toml") + ">Start a house theme from it</a></p></section>";
    $b[] = "<section id=\"colours\"><h2>Colours</h2><div class=\"schemes\">" +
        "<div><h3>Light</h3>" + swatches($t.light) + "</div>" +
        "<div><h3>Dark</h3>" + swatches($t.dark) + "</div></div></section>";
    $b[] = "<section id=\"code\"><h2>Code</h2><div class=\"schemes\">" +
        "<div>" + code($web.light, $web.syntaxLight, "light") + tokens($web.syntaxLight) +
        "</div>" +
        "<div>" + code($web.dark, $web.syntaxDark, "dark") + tokens($web.syntaxDark) +
        "</div></div></section>";
    $b[] = "<section id=\"type\"><h2>Type</h2><p>The theme names a role per slot; each layer " +
        "draws the role with its own fonts.</p>" + fonts($t) + "<p>Corner radius " +
        convert.toString($t.radius) + " px, text measure " + convert.toString($t.contentWidth) +
        " px.</p></section>";
    $b[] = "<section id=\"wcag\"><h2>Accessibility (WCAG)</h2>" + wcag($t) + "</section>";
    $b[] = "<section id=\"screenshots\"><h2>In the apps</h2>" + shots($t.name, $out) + "</section>";
    $b[] = "<section id=\"use\"><h2>Use it</h2>" + usage($t.name) + "</section>";
    return page($t.label + " - Jennifer themes", $t.name, "../", "", strings.join($b, "\n"));
}

# card is one theme on the index.
func card(t as model.Theme) {
    def strip as list of string;
    for (def value in [
        $t.light.bg,
        $t.light.surface,
        $t.light.text,
        $t.light.accent,
        $t.dark.bg,
        $t.dark.surface,
        $t.dark.text,
        $t.dark.accent
    ]) {
        $strip[] = "<span" + attr("style", "background: " + $value) + "></span>";
    }
    return "<a class=\"theme-card\"" + attr("href", "themes/" + $t.name + ".html") + ">" +
        "<span class=\"strip\">" + strings.join($strip, "") + "</span>" +
        "<span class=\"theme-name\">" + esc($t.label) + " <code>" + esc($t.name) +
        "</code></span>" +
        "<span class=\"theme-desc\">" + esc($t.description) + "</span>" +
        "<span class=\"theme-foot\">" + badge($t) + "</span></a>";
}

# index is the front page.
func index() {
    def cards as list of string;
    def options as list of string;
    for (def name in themes.names()) {
        def t as model.Theme init themes.byName($name);
        $cards[] = card($t);
        def selected as string init "";
        if ($name == SITE_THEME) {
            $selected = " selected";
        }
        $options[] = "<option" + attr("value", $name) + $selected + ">" + esc($t.label) +
            "</option>";
    }
    def body as string init "<section class=\"hero\"><h1>Jennifer themes</h1><p class=\"lede\">" +
        "One set of themes for Jennifer's own apps. <code>theme = \"nordic\"</code> " +
        "means the same " +
        "colours, type and corners in a grimoire book, a cantrip talk and a lore wiki, " +
        "and a house " +
        "theme written once works in all three.</p><p><label>Wear a theme on this site " +
        "<select id=\"theme-picker\">" + strings.join($options, "") + "</select></label></p>" +
        "</section><section><div class=\"theme-grid\">" + strings.join($cards, "\n") +
        "</div></section><section class=\"two\"><article class=\"card\"><h2>Theme files</h2>" +
        "<p>A house theme is a TOML file that extends one of these. " +
        "<a href=\"format.html\">The format</a>.</p></article><article class=\"card\">" +
        "<h2>Layers</h2><p>A theme looks the same on a web page, a slide and paper; each " +
        "layer changes only what its medium forces: fonts, and paper has no dark mode. " +
        "<a href=\"guide.html\">Write a house theme</a>.</p></article></section>";
    return page("Jennifer themes", SITE_THEME, "", "index.html", $body);
}

# table writes a two-column reference table.
func table(head as list of string, rows as list of list of string) {
    def out as list of string;
    $out[] = "<table><thead><tr><th>" + esc($head[0]) + "</th><th>" + esc($head[1]) +
        "</th></tr></thead><tbody>";
    for (def row in $rows) {
        $out[] = "<tr><td><code>" + esc($row[0]) + "</code></td><td>" + esc($row[1]) + "</td></tr>";
    }
    $out[] = "</tbody></table>";
    return strings.join($out, "\n");
}

# format is the theme-file reference.
func format() {
    def slots as list of list of string;
    for (def slot in model.SLOTS) {
        $slots[] = [$slot, roleOf($slot)];
    }
    def b as list of string;
    $b[] = "<section class=\"hero\"><h1>Theme files</h1><p class=\"lede\">A house theme is a " +
        "TOML file an app's configuration names instead of a shipped theme. Anything it leaves " +
        "out comes from the theme it extends. The file is strict: an unknown key or an unusable " +
        "value stops the build with a message naming it.</p></section>";
    $b[] = "<section><h2>Top level</h2>" +
        table(
        ["Key", "Meaning"],
        [
            ["name", "the theme's identifier (default: the file name)"],
            ["label", "its human-readable name (default: the name)"],
            ["description", "one line on what it looks like"],
            ["extends", "the shipped theme it starts from (default: the app's default theme)"],
            ["radius", "corner radius in pixels, 0 to 64"],
            ["contentWidth", "text measure in pixels, 480 to 1600"],
            ["stylesheet", "extra CSS for the app, next to the theme file"],
            ["files", "files that CSS needs, next to the theme file, copied by the app"]
        ]) + "</section>";
    $b[] = "<section><h2>[light] and [dark]</h2><p>Any of the palette slots, as " +
        "<code>#rgb</code>, " +
        "<code>#rrggbb</code>, <code>#rrggbbaa</code>, <code>rgb()</code>, <code>rgba()</code>, " +
        "<code>hsl()</code> or <code>hsla()</code>. The light slots a PDF draws with (surface, " +
        "surfaceAlt, border, muted, accent, codeBg) must be <code>#rrggbb</code> in the print " +
        "layer.</p>" + table(["Slot", "Used for"], $slots) + "</section>";
    $b[] = "<section><h2>[syntax.light] and [syntax.dark]</h2><p>Code colours, as <code>#rgb" +
        "</code> or <code>#rrggbb</code>: they are measured and, where needed, adjusted to " +
        "reach the theme's contrast on the code background. Keys: " +
        esc(strings.join(model.SYNTAX_TOKENS, ", ")) + ".</p></section>";
    $b[] = "<section><h2>[fonts]</h2><p><code>body</code>, <code>heading</code> and " +
        "<code>mono</code>, each a role (<code>sans</code>, <code>serif</code>, <code>mono" +
        "</code>) that every layer maps to its own fonts, or a literal CSS font stack. A " +
        "literal stack is used as written on screen, and printed with the PDF font of the " +
        "generic family it ends in.</p></section>";
    $b[] = "<section><h2>[[font]]</h2><p>A self-hosted face: <code>family</code>, <code>file" +
        "</code> (.woff2, .woff, .ttf, .otf, next to the theme file), and optionally <code>weight" +
        "</code>, <code>stretch</code>, <code>style</code>. The app writes the <code>@font-face" +
        "</code> rule and copies the file; name the family in a <code>[fonts]</code> stack." +
        "</p></section>";
    $b[] = "<section><h2>[web], [slides], [print]</h2><p>The same <code>light</code>, " +
        "<code>dark</code>, <code>syntax</code> and <code>fonts</code> tables for one " +
        "layer only, " +
        "plus a <code>stylesheet</code> for that layer, used instead of the top-level one: " +
        "<code>[print.light]</code> sets a colour on paper alone, <code>[web] stylesheet</code> " +
        "keeps a rule written for a book's layout out of the slides.</p></section>";
    return page(
        "Theme files - Jennifer themes",
        SITE_THEME,
        "",
        "format.html",
        strings.join($b, "\n"));
}

# guide is the house-theme guide, with the Jennifer docs theme as its example.
func guide() {
    def example as string init fs.readString("tests/fixtures/jennifer/jennifer.toml");
    def b as list of string;
    $b[] = "<section class=\"hero\"><h1>Write a house theme</h1><p class=\"lede\">Start from " +
        "the shipped theme closest to what you want, change what differs, and name the file " +
        "where the app expects a theme.</p></section>";
    $b[] = "<section><h2>1. Start from a theme</h2><p>Every theme page has a <em>Start a house " +
        "theme from it</em> link: the theme as a file, every value written out. Keep " +
        "<code>extends</code>, rename it, and delete every value you do not change.</p></section>";
    $b[] = "<section><h2>2. Name it in the app</h2><p>A path ending in <code>.toml</code>, " +
        "relative to the app's configuration: <code>theme = \"theme/house.toml\"</code> in " +
        "<code>grimoire.toml</code>'s <code>[html]</code> or in <code>lore.toml</code>, " +
        "<code>theme: theme/house.toml</code> in a cantrip talk.</p></section>";
    $b[] = "<section><h2>3. Check the contrast</h2><p>Text keeps 4.5:1 against its background " +
        "(WCAG AA). The theme pages show the measured ratios of every shipped theme; measure " +
        "yours the same way.</p></section>";
    $b[] = "<section><h2>The Jennifer docs theme</h2><p>The official Jennifer manual wears a " +
        "house theme: the website's ink and ember, extending <code>carbon</code>. Its " +
        "stylesheet once carried the self-hosted fonts and the code colours as CSS; both now " +
        "have tables of their own (<code>[[font]]</code>, <code>[syntax.light]</code>), which " +
        "work in every app and on paper. What stays CSS is what belongs to one app's layout." +
        "</p><pre><code>" + esc($example) + "</code></pre></section>";
    return page(
        "House theme guide - Jennifer themes",
        SITE_THEME,
        "",
        "guide.html",
        strings.join($b, "\n"));
}

# copyStatic copies the hand-written assets.
func copyStatic(out as string) {
    for (def name in fs.list("site/static")) {
        def from as string init path.join("site/static", $name);
        if (fs.isFile($from)) {
            fs.writeBytes(path.join($out, "assets", $name), fs.readBytes($from));
        }
    }
}

def outDir as string init "build/site";
if (len(os.ARGS) > 1) {
    $outDir = os.ARGS[1];
}
for (def dir in ["", "assets", "assets/themes", "themes"]) {
    fs.mkdirAll(path.join($outDir, $dir));
}
copyStatic($outDir);
def cssOptions as css.CssOptions init css.CssOptions{
    prefix: PREFIX,
    attribute: "data-mode",
    autoValue: ""
};
for (def t in themes.all()) {
    fs.writeString(
        path.join($outDir, "assets/themes", $t.name + ".css"),
        css.stylesheet(themes.forLayer($t, "web"), $cssOptions));
    fs.writeString(path.join($outDir, "themes", $t.name + ".html"), themePage($t, $outDir));
    fs.writeString(
        path.join($outDir, "themes", $t.name + ".toml"),
        themefile.houseFile($t, themes.pageUrl($t.name), themes.SITE + "format.html"));
}
fs.writeString(path.join($outDir, "index.html"), index());
fs.writeString(path.join($outDir, "format.html"), format());
fs.writeString(path.join($outDir, "guide.html"), guide());
fs.writeString(path.join($outDir, ".nojekyll"), "");
io.printf("site: %d themes written to %s\n", len(themes.all()), $outDir);
