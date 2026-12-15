# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * Theme files: a house theme read from TOML instead of shipped.
 *
 * An app's configuration names a file (`theme = "theme/house.toml"`); the file
 * gives what a shipped theme gives, and anything it leaves out comes from the
 * shipped theme it `extends`. On top of grimoire's format, from which this is
 * ported (every file grimoire accepts loads unchanged), a file may set:
 *
 * - `[syntax.light]` / `[syntax.dark]`: the code colours;
 * - `[[font]]`: self-hosted faces, for which `css.fontFaces` writes the
 *   `@font-face` rules and whose files join `files`;
 * - `[web]`, `[slides]`, `[print]`: the same tables per layer (`light`,
 *   `dark`, `syntax`, `fonts`) plus a `stylesheet` for that layer only.
 *
 * `stylesheet` and `files` are returned as paths for the app to use: CSS in a
 * theme file is written against one app's layout, so only the app knows what
 * to do with it.
 *
 * Strict: a theme file is something a configuration asked for by name, so a
 * missing file, an unknown key or an unusable value stops with a message
 * naming it (kind "theme", the file in the error's `file`). Every value ends
 * up in a stylesheet, which is also why values are checked, not passed through.
 * @module themefile
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use toml;
use fs;
use path;
use strings;
use regex;
use lists;
use convert;
use maps;

import "./model.j" as model;
import "./colour.j" as colour;
import "./layer.j" as layer;
import "./catalog.j" as catalog;

/**
 * A theme read from a file, with what an app needs beyond the theme.
 * @field theme {model.Theme} the theme, every slot filled
 * @field dir {string} the directory the theme file sits in; every path below
 *     is relative to it
 * @field stylesheet {string} the stylesheet for every layer, `""` for none
 * @field layerStylesheets {map of string to string} a stylesheet per layer, by
 *     layer name, used instead of `stylesheet` for that layer
 * @field files {list of string} files the app copies beside its CSS: the
 *     `files` list, then each font face's file
 * @field faces {list of model.FontFace} the self-hosted font faces
 */
export def struct Loaded {
    theme as model.Theme,
    dir as string,
    stylesheet as string,
    layerStylesheets as map of string to string,
    files as list of string,
    faces as list of model.FontFace
};

# The keys a theme file may carry at its top level.
def const TOP_KEYS as list of string init [
    "name",
    "label",
    "description",
    "extends",
    "radius",
    "contentWidth",
    "stylesheet",
    "files",
    "fonts",
    "light",
    "dark",
    "syntax",
    "font",
    "web",
    "slides",
    "print"
];

# The keys of a layer table.
def const LAYER_KEYS as list of string init ["stylesheet", "fonts", "light", "dark", "syntax"];

# The keys of a [[font]] entry.
def const FACE_KEYS as list of string init ["family", "file", "weight", "stretch", "style"];

# The schemes a [syntax] table holds.
def const SCHEMES as list of string init ["light", "dark"];

# The light-scheme slots a PDF draws with in the print layer; a PDF writer
# takes `#rrggbb` only. Grimoire's printed book has always required these.
def const PRINTED_SLOTS as list of string init [
    "surface",
    "surfaceAlt",
    "border",
    "muted",
    "accent",
    "codeBg"
];

# The font file extensions a face may use.
def const FACE_FORMATS as list of string init [".woff2", ".woff", ".ttf", ".otf"];

/**
 * Whether a theme setting names a file rather than a shipped theme.
 * @param spec {string} the setting
 * @return {bool} true when it ends in `.toml`
 */
export func isFile(spec as string) as bool {
    return strings.endsWith($spec, ".toml");
}

/**
 * Read a theme file.
 * @param file {string} the theme file
 * @param defaultBase {string} the shipped theme to extend when the file names
 *     none (the app's default theme)
 * @return {Loaded} the theme and its extras
 * @throws {Error} kind "theme" when the file is missing or unusable, or
 *     extends a theme that is not shipped
 */
export func load(file as string, defaultBase as string) as Loaded {
    def doc as toml.Value init read($file);
    checkKeys($file, $doc, "", TOP_KEYS);
    def baseName as string init text($file, $doc, "/extends", $defaultBase);
    def t as model.Theme init base($file, $baseName);
    $t.name = text($file, $doc, "/name", path.stem($file));
    $t.label = text($file, $doc, "/label", $t.name);
    $t.description = text($file, $doc, "/description", "");
    $t.radius = number($file, $doc, "/radius", $t.radius, 0, 64);
    $t.contentWidth = number($file, $doc, "/contentWidth", $t.contentWidth, 480, 1600);
    $t.fonts = fontsFrom($file, $doc, "/fonts", $t.fonts);
    $t.light = paletteFrom($file, $doc, "/light", $t.light);
    $t.dark = paletteFrom($file, $doc, "/dark", $t.dark);
    if (toml.has($doc, "/syntax")) {
        checkKeys($file, $doc, "/syntax", SCHEMES);
        $t.syntaxLight = syntaxFrom($file, $doc, "/syntax/light", $t.syntaxLight);
        $t.syntaxDark = syntaxFrom($file, $doc, "/syntax/dark", $t.syntaxDark);
    }
    def dir as string init path.dir($file);
    def sheets as map of string to string;
    for (def name in model.LAYERS) {
        def table as string init "/" + $name;
        if (not toml.has($doc, $table)) {
            continue;
        }
        checkKeys($file, $doc, $table, LAYER_KEYS);
        $t.overrides = layerOverrides($file, $doc, $name, $t.overrides);
        def sheet as string init text($file, $doc, $table + "/stylesheet", "");
        if ($sheet != "") {
            $sheets[$name] = existing($file, $dir, $name + ".stylesheet", $sheet);
        }
    }
    checkPrinted($file, $t);
    def stylesheet as string init text($file, $doc, "/stylesheet", "");
    if ($stylesheet != "") {
        $stylesheet = existing($file, $dir, "stylesheet", $stylesheet);
    }
    def files as list of string init fileList($file, $doc, $dir);
    def faces as list of model.FontFace init facesFrom($file, $doc, $dir);
    for (def f in $faces) {
        if (not lists.contains($files, $f.file)) {
            $files[] = $f.file;
        }
    }
    return Loaded{
        theme: $t,
        dir: $dir,
        stylesheet: $stylesheet,
        layerStylesheets: $sheets,
        files: $files,
        faces: $faces
    };
}

/**
 * The name of the shipped theme a theme file extends.
 * @param file {string} the theme file
 * @return {string} the `extends` value, `""` when the file names none
 * @throws {Error} kind "theme" when the file is missing or not TOML
 */
export func extendsOf(file as string) as string {
    return text($file, read($file), "/extends", "");
}

/**
 * The stylesheet a loaded theme file brings for one layer: that layer's own,
 * else the one for every layer.
 * @param l {Loaded} the loaded theme file
 * @param name {string} one of `model.LAYERS`
 * @return {string} the path relative to `l.dir`, `""` for none
 */
export func stylesheetFor(l as Loaded, name as string) as string {
    if (maps.has($l.layerStylesheets, $name)) {
        return $l.layerStylesheets[$name];
    }
    return $l.stylesheet;
}

# tomlPalette writes one palette as a theme-file table.
func tomlPalette(table as string, p as model.Palette) {
    def out as list of string;
    $out[] = "[" + $table + "]";
    for (def slot in model.SLOTS) {
        $out[] = $slot + " = \"" + model.slotOf($p, $slot) + "\"";
    }
    return strings.join($out, "\n");
}

# tomlSyntax writes one set of code colours as a theme-file table.
func tomlSyntax(table as string, s as model.Syntax) {
    def out as list of string;
    $out[] = "[" + $table + "]";
    for (def token in model.SYNTAX_TOKENS) {
        $out[] = $token + " = \"" + model.tokenOf($s, $token) + "\"";
    }
    return strings.join($out, "\n");
}

/**
 * A shipped theme written out as a theme file to start a house theme from:
 * `extends` the theme and repeats every value, so each one can be changed or
 * deleted. Loading it gives the theme back under the name `house`.
 * @param t {model.Theme} the theme
 * @param page {string} where the theme is shown, for the header comment
 * @param format {string} where the format is described, for the header comment
 * @return {string} the TOML text
 */
export func houseFile(t as model.Theme, page as string, format as string) as string {
    def out as list of string;
    $out[] = "# A house theme, starting from " + $t.label + " (" + $page + ").";
    $out[] = "# Change what you need and delete the rest: what this file leaves out comes";
    $out[] = "# from the theme it extends. The format: " + $format;
    $out[] = "";
    $out[] = "name = \"house\"";
    $out[] = "label = \"House\"";
    $out[] = "description = \"Our own colours, after " + $t.label + ".\"";
    $out[] = "extends = \"" + $t.name + "\"";
    $out[] = "radius = " + convert.toString($t.radius);
    $out[] = "contentWidth = " + convert.toString($t.contentWidth);
    $out[] = "";
    $out[] = "[fonts]";
    for (def slot in model.FONT_SLOTS) {
        $out[] = $slot + " = \"" + model.fontOf($t.fonts, $slot) + "\"";
    }
    $out[] = "";
    $out[] = tomlPalette("light", $t.light);
    $out[] = "";
    $out[] = tomlPalette("dark", $t.dark);
    $out[] = "";
    $out[] = tomlSyntax("syntax.light", $t.syntaxLight);
    $out[] = "";
    $out[] = tomlSyntax("syntax.dark", $t.syntaxDark);
    return strings.join($out, "\n") + "\n";
}

# read decodes a theme file.
func read(file as string) {
    if (not fs.isFile($file)) {
        bad($file, "no such theme file");
    }
    def doc as toml.Value init toml.decode("");
    try {
        $doc = toml.decode(fs.readString($file));
    } catch (e) {
        bad($file, "not a TOML document: " + $e.message);
    }
    return $doc;
}

# base looks up the shipped theme a file extends.
func base(file as string, name as string) {
    for (def t in catalog.all()) {
        if ($t.name == $name) {
            return $t;
        }
    }
    def known as list of string;
    for (def t in catalog.all()) {
        $known[] = $t.name;
    }
    bad(
        $file,
        "extends " + $name + ", which is not a shipped theme; known: " +
            strings.join($known, ", "));
    return catalog.all()[0];
}

# paletteFrom overlays a [light] or [dark] table on a palette.
func paletteFrom(file as string, doc as toml.Value, table as string, p as model.Palette) {
    if (not toml.has($doc, $table)) {
        return $p;
    }
    checkKeys($file, $doc, $table, model.SLOTS);
    def out as model.Palette init $p;
    for (def slot in toml.keys($doc, $table)) {
        $out = model.withSlot($out, $slot, colourAt($file, $doc, $table + "/" + $slot));
    }
    return $out;
}

# syntaxFrom overlays a [syntax.light] or [syntax.dark] table on code colours.
func syntaxFrom(file as string, doc as toml.Value, table as string, s as model.Syntax) {
    if (not toml.has($doc, $table)) {
        return $s;
    }
    checkKeys($file, $doc, $table, model.SYNTAX_TOKENS);
    def out as model.Syntax init $s;
    for (def token in toml.keys($doc, $table)) {
        $out = model.withToken($out, $token, codeColourAt($file, $doc, $table + "/" + $token));
    }
    return $out;
}

# fontsFrom overlays a [fonts] table on the font slots.
func fontsFrom(file as string, doc as toml.Value, table as string, f as model.Fonts) {
    if (not toml.has($doc, $table)) {
        return $f;
    }
    checkKeys($file, $doc, $table, model.FONT_SLOTS);
    def out as model.Fonts init $f;
    for (def slot in toml.keys($doc, $table)) {
        $out = model.withFont($out, $slot, font($file, $doc, $table + "/" + $slot));
    }
    return $out;
}

# layerOverrides records one layer table's values as `<layer>.<path>` overrides.
func layerOverrides(
    file as string,
    doc as toml.Value,
    name as string,
    overrides as map of string to string) {
    def out as map of string to string init $overrides;
    def table as string init "/" + $name;
    for (def scheme in SCHEMES) {
        def ptr as string init $table + "/" + $scheme;
        if (not toml.has($doc, $ptr)) {
            continue;
        }
        checkKeys($file, $doc, $ptr, model.SLOTS);
        for (def slot in toml.keys($doc, $ptr)) {
            $out[$name + "." + $scheme + "." + $slot] = colourAt($file, $doc, $ptr + "/" + $slot);
        }
    }
    if (toml.has($doc, $table + "/fonts")) {
        checkKeys($file, $doc, $table + "/fonts", model.FONT_SLOTS);
        for (def slot in toml.keys($doc, $table + "/fonts")) {
            $out[$name + ".fonts." + $slot] = font($file, $doc, $table + "/fonts/" + $slot);
        }
    }
    if (toml.has($doc, $table + "/syntax")) {
        checkKeys($file, $doc, $table + "/syntax", SCHEMES);
        for (def scheme in toml.keys($doc, $table + "/syntax")) {
            def ptr as string init $table + "/syntax/" + $scheme;
            checkKeys($file, $doc, $ptr, model.SYNTAX_TOKENS);
            for (def token in toml.keys($doc, $ptr)) {
                $out[$name + ".syntax." + $scheme + "." + $token] = codeColourAt(
                    $file,
                    $doc,
                    $ptr + "/" + $token);
            }
        }
    }
    return $out;
}

# checkPrinted requires the slots a PDF draws with to be `#rrggbb` in the
# print layer, after the file's [print] overrides.
func checkPrinted(file as string, t as model.Theme) {
    def printed as model.Resolved init layer.forLayer($t, "print");
    for (def slot in PRINTED_SLOTS) {
        def value as string init model.slotOf($printed.light, $slot);
        if (not colour.isHex6($value)) {
            bad(
                $file,
                "light." + $slot + " must be #rrggbb: the printed output draws with it (got " +
                    $value + "); set it in [print.light] to keep a different screen value");
        }
    }
}

# fileList reads the `files` list: paths next to the theme.
func fileList(file as string, doc as toml.Value, dir as string) {
    def out as list of string;
    if (not toml.has($doc, "/files")) {
        return $out;
    }
    if (toml.typeOf($doc, "/files") != "list") {
        bad($file, "files must be a list of paths");
    }
    for (def i in 0..toml.length($doc, "/files")) {
        def ptr as string init "/files/" + convert.toString($i);
        if (toml.typeOf($doc, $ptr) != "string") {
            bad($file, "files must be a list of paths");
        }
        $out[] = existing($file, $dir, "files", toml.asString($doc, $ptr));
    }
    return $out;
}

# facesFrom reads the [[font]] entries.
func facesFrom(file as string, doc as toml.Value, dir as string) {
    def out as list of model.FontFace;
    if (not toml.has($doc, "/font")) {
        return $out;
    }
    if (toml.typeOf($doc, "/font") != "list") {
        bad($file, "font must be an array of tables: [[font]]");
    }
    for (def i in 0..toml.length($doc, "/font")) {
        def ptr as string init "/font/" + convert.toString($i);
        checkKeys($file, $doc, $ptr, FACE_KEYS);
        def family as string init text($file, $doc, $ptr + "/family", "");
        if (strings.trim($family) == "" or strings.contains($family, "\"") or
            strings.contains($family, "\\")) {
            bad($file, "font.family must be a name without quotes or backslashes");
        }
        def face as string init text($file, $doc, $ptr + "/file", "");
        if (not lists.contains(FACE_FORMATS, strings.lower(path.ext($face)))) {
            bad(
                $file,
                "font.file must be one of " + strings.join(FACE_FORMATS, ", ") + ": " + $face);
        }
        $out[] = model.FontFace{
            family: $family,
            file: existing($file, $dir, "font.file", $face),
            weight: descriptor($file, $doc, $ptr + "/weight", ""),
            stretch: descriptor($file, $doc, $ptr + "/stretch", ""),
            style: descriptor($file, $doc, $ptr + "/style", "normal")
        };
    }
    return $out;
}

# checkKeys refuses a key the table does not define.
func checkKeys(file as string, doc as toml.Value, table as string, allowed as list of string) {
    if (toml.typeOf($doc, $table) != "map") {
        bad($file, "[" + where($table) + "] must be a table");
    }
    for (def key in toml.keys($doc, $table)) {
        if (not lists.contains($allowed, $key)) {
            def at as string init "";
            if ($table != "") {
                $at = " in [" + where($table) + "]";
            }
            bad($file, "unknown key " + $key + $at + "; known: " + strings.join($allowed, ", "));
        }
    }
}

# where writes a TOML pointer as the dotted name a theme file uses.
func where(ptr as string) {
    if ($ptr == "") {
        return "";
    }
    return strings.replace($ptr[1..], "/", ".");
}

# text reads an optional string value.
func text(file as string, doc as toml.Value, ptr as string, deflt as string) {
    if (not toml.has($doc, $ptr)) {
        return $deflt;
    }
    if (toml.typeOf($doc, $ptr) != "string") {
        bad($file, where($ptr) + " must be a string");
    }
    def value as string init toml.asString($doc, $ptr);
    if (regex.matches('[<>{};]', $value)) {
        bad($file, where($ptr) + ' may not contain any of < > { } ;');
    }
    return $value;
}

# number reads an optional int value within bounds.
func number(file as string, doc as toml.Value, ptr as string, deflt as int, lo as int, hi as int) {
    if (not toml.has($doc, $ptr)) {
        return $deflt;
    }
    if (toml.typeOf($doc, $ptr) != "int") {
        bad($file, where($ptr) + " must be an integer");
    }
    def value as int init toml.asInt($doc, $ptr);
    if ($value < $lo or $value > $hi) {
        bad($file, where($ptr) + " must be from {$lo} to {$hi}, got {$value}");
    }
    return $value;
}

# colourAt reads a colour value.
func colourAt(file as string, doc as toml.Value, ptr as string) {
    if (toml.typeOf($doc, $ptr) != "string") {
        bad($file, where($ptr) + " must be a colour string");
    }
    def value as string init strings.trim(toml.asString($doc, $ptr));
    if (not colour.isColour($value)) {
        bad(
            $file,
            where($ptr) + " is not a colour: " + $value +
                " (use #rgb, #rrggbb, #rrggbbaa, rgb(), rgba(), hsl() or hsla())");
    }
    return $value;
}

# codeColourAt reads a code colour: opaque hex, since it is made legible on
# its code background.
func codeColourAt(file as string, doc as toml.Value, ptr as string) {
    def value as string init colourAt($file, $doc, $ptr);
    if (not colour.isOpaqueHex($value)) {
        bad(
            $file,
            where($ptr) + " must be #rgb or #rrggbb: code colours are measured for contrast");
    }
    return $value;
}

# font reads a font slot: a role, or a stack that cannot end its declaration.
func font(file as string, doc as toml.Value, ptr as string) {
    def value as string init text($file, $doc, $ptr, "");
    if (strings.trim($value) == "") {
        bad($file, where($ptr) + " may not be empty");
    }
    if (strings.contains($value, "\\")) {
        bad($file, where($ptr) + " may not contain a backslash");
    }
    return $value;
}

# descriptor reads an optional @font-face descriptor value.
func descriptor(file as string, doc as toml.Value, ptr as string, deflt as string) {
    def value as string init text($file, $doc, $ptr, $deflt);
    if (not regex.matches('^[0-9a-z% .-]*$', $value)) {
        bad($file, where($ptr) + " may hold only numbers, letters, %, dots and spaces");
    }
    return $value;
}

# existing checks a path the theme names: relative to the theme, inside its
# directory, and a file.
func existing(file as string, dir as string, what as string, value as string) {
    def clean as string init path.clean($value);
    if ($value == "" or path.isAbs($value) or $clean == ".." or strings.startsWith($clean, "../")) {
        bad($file, $what + ": " + $value + " must be a path inside the theme's directory");
    }
    if (not fs.isFile(path.join($dir, $clean))) {
        bad($file, $what + ": " + $value + " is not a file next to the theme");
    }
    return $clean;
}

# bad stops over the theme file.
func bad(file as string, message as string) {
    throw Error{
        kind: "theme",
        message: "theme " + $file + ": " + $message,
        file: $file,
        line: 0,
        col: 0
    };
}
