# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * A resolved theme as CSS custom properties.
 *
 * Two levels. The rows (`paletteRows`, `syntaxRows`, ...) are the building
 * blocks for an app that keeps its own selectors and its own block layout:
 * each row is `--<prefix>-<name>: <value>`, without indent or `;`, and `block`
 * indents and terminates them. `stylesheet` puts them together for an app that
 * has no layout of its own to keep: the light scheme on `:root`, the dark one
 * under `prefers-color-scheme` and under an explicit attribute, and the light
 * one under the attribute too, so a page can override the system either way.
 *
 * Every name takes the app's prefix (grimoire's `gr`, whose `--gr-syn-*` and
 * `--gr-adm-*` are documented override points); an empty prefix gives bare
 * names (`--bg`).
 * @module css
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use strings;
use convert;

import "./model.j" as model;
import "./admonition.j" as admonition;

/**
 * How `stylesheet` names its properties and selects a mode. Every field must
 * be given.
 * @field prefix {string} the property prefix: `gr` gives `--gr-bg`, `""` gives `--bg`
 * @field attribute {string} the root attribute that selects a mode, e.g. `data-theme`
 * @field autoValue {string} the attribute value meaning "follow the system", or
 *     `""` when following the system is the attribute's absence
 */
export def struct CssOptions {
    prefix as string,
    attribute as string,
    autoValue as string
};

/**
 * One custom property's name.
 * @param prefix {string} the app's prefix, `""` for none
 * @param name {string} the property's own name, e.g. `surface-alt`
 * @return {string} `--<prefix>-<name>`, or `--<name>` without a prefix
 */
export func property(prefix as string, name as string) as string {
    if ($prefix == "") {
        return "--" + $name;
    }
    return "--" + $prefix + "-" + $name;
}

/**
 * A palette slot's property name, without the prefix: the slot in kebab case.
 * @param slot {string} one of `model.SLOTS`
 * @return {string} e.g. `surface-alt` for `surfaceAlt`
 */
export func slotName(slot as string) as string {
    def out as string init "";
    for (def ch in strings.chars($slot)) {
        def lower as string init strings.lower($ch);
        if ($lower != $ch) {
            $out = $out + "-" + $lower;
        } else {
            $out = $out + $ch;
        }
    }
    return $out;
}

/**
 * A palette as rows, in `model.SLOTS` order.
 * @param p {model.Palette} the palette
 * @param prefix {string} the app's prefix
 * @return {list of string} one `--<prefix>-<slot>: <colour>` row per slot
 */
export func paletteRows(p as model.Palette, prefix as string) as list of string {
    def out as list of string;
    for (def slot in model.SLOTS) {
        $out[] = property($prefix, slotName($slot)) + ": " + model.slotOf($p, $slot);
    }
    return $out;
}

/**
 * Code colours as rows, in `model.SYNTAX_TOKENS` order.
 * @param s {model.Syntax} the code colours
 * @param prefix {string} the app's prefix
 * @return {list of string} one `--<prefix>-syn-<token>: <colour>` row per token
 */
export func syntaxRows(s as model.Syntax, prefix as string) as list of string {
    def out as list of string;
    for (def token in model.SYNTAX_TOKENS) {
        $out[] = property($prefix, "syn-" + $token) + ": " + model.tokenOf($s, $token);
    }
    return $out;
}

/**
 * The admonition colours as rows: each kind's accent, then its fill.
 * @param dark {bool} true for the dark scheme
 * @param prefix {string} the app's prefix
 * @return {list of string} `--<prefix>-adm-<kind>` and `--<prefix>-adm-<kind>-fill` rows
 */
export func admonitionRows(dark as bool, prefix as string) as list of string {
    def out as list of string;
    for (def a in admonition.colours($dark)) {
        $out[] = property($prefix, "adm-" + $a.kind) + ": " + $a.accent;
        $out[] = property($prefix, "adm-" + $a.kind + "-fill") + ": " + $a.fill;
    }
    return $out;
}

/**
 * The theme's fonts and metrics as rows: body, heading and mono font, the
 * corner radius and the measure.
 * @param r {model.Resolved} the resolved theme
 * @param prefix {string} the app's prefix
 * @return {list of string} the five rows
 */
export func metricRows(r as model.Resolved, prefix as string) as list of string {
    return [
        property($prefix, "font-body") + ": " + $r.fontBody,
        property($prefix, "font-heading") + ": " + $r.fontHeading,
        property($prefix, "font-mono") + ": " + $r.fontMono,
        property($prefix, "radius") + ": " + convert.toString($r.radius) + "px",
        property($prefix, "content-w") + ": " + convert.toString($r.contentWidth) + "px"
    ];
}

/**
 * Rows as a declaration block body: each indented and ended with `;`, one per
 * line, no trailing newline.
 * @param rows {list of string} the rows
 * @param indent {string} the indent before each
 * @return {string} the declarations
 */
export func block(rows as list of string, indent as string) as string {
    def out as list of string;
    for (def row in $rows) {
        $out[] = $indent + $row + ";";
    }
    return strings.join($out, "\n");
}

/**
 * A complete stylesheet of custom properties for a resolved theme: fonts,
 * metrics, palette, code and admonition colours, for both schemes and every
 * way a mode is chosen. An app adds its own rules, which read only the
 * properties.
 * @param r {model.Resolved} the resolved theme
 * @param o {CssOptions} the prefix and the mode attribute
 * @return {string} the stylesheet
 */
export func stylesheet(r as model.Resolved, o as CssOptions) as string {
    def light as list of string init schemeRows($r, false, $o.prefix);
    def dark as list of string init schemeRows($r, true, $o.prefix);
    def attr as string init ":root[" + $o.attribute + "=\"";
    def system as string init ":root:not([" + $o.attribute + "=\"light\"])";
    if ($o.autoValue != "") {
        $system = $attr + $o.autoValue + "\"]";
    }
    def out as list of string;
    $out[] = "/* theme: " + $r.label + " (" + $r.name + "), layer " + $r.layer + " */";
    $out[] = ':root {';
    $out[] = block(metricRows($r, $o.prefix), "    ");
    $out[] = block($light, "    ");
    $out[] = '}';
    $out[] = "";
    $out[] = '@media (prefers-color-scheme: dark) {';
    $out[] = "    " + $system + ' {';
    $out[] = block($dark, "        ");
    $out[] = '    }';
    $out[] = '}';
    $out[] = "";
    $out[] = $attr + 'dark"] {';
    $out[] = block($dark, "    ");
    $out[] = '}';
    $out[] = "";
    $out[] = $attr + 'light"] {';
    $out[] = block($light, "    ");
    $out[] = '}';
    return strings.join($out, "\n") + "\n";
}

/**
 * `@font-face` rules for a theme file's self-hosted faces.
 * @param faces {list of model.FontFace} the faces
 * @param urlPrefix {string} prepended to each face's file, e.g. `assets/`
 * @return {string} one rule per face, `""` for none
 */
export func fontFaces(faces as list of model.FontFace, urlPrefix as string) as string {
    def out as list of string;
    for (def f in $faces) {
        $out[] = '@font-face {';
        $out[] = "  font-family: \"" + $f.family + "\";";
        def url as string init $urlPrefix + $f.file;
        $out[] = "  src: url(\"" + $url + "\") format(\"" + format($f.file) + "\");";
        if ($f.weight != "") {
            $out[] = "  font-weight: " + $f.weight + ";";
        }
        if ($f.stretch != "") {
            $out[] = "  font-stretch: " + $f.stretch + ";";
        }
        $out[] = "  font-style: " + $f.style + ";";
        $out[] = "  font-display: optional;";
        $out[] = '}';
        $out[] = "";
    }
    return strings.join($out, "\n");
}

# schemeRows is one scheme's palette, code and admonition rows.
func schemeRows(r as model.Resolved, dark as bool, prefix as string) {
    def out as list of string;
    if ($dark) {
        $out = paletteRows($r.dark, $prefix);
        for (def row in syntaxRows($r.syntaxDark, $prefix)) {
            $out[] = $row;
        }
    } else {
        $out = paletteRows($r.light, $prefix);
        for (def row in syntaxRows($r.syntaxLight, $prefix)) {
            $out[] = $row;
        }
    }
    for (def row in admonitionRows($dark, $prefix)) {
        $out[] = $row;
    }
    return $out;
}

# format is the CSS format hint for a font file's extension.
func format(file as string) {
    def lower as string init strings.lower($file);
    if (strings.endsWith($lower, ".woff2")) {
        return "woff2";
    }
    if (strings.endsWith($lower, ".woff")) {
        return "woff";
    }
    if (strings.endsWith($lower, ".otf")) {
        return "opentype";
    }
    return "truetype";
}
