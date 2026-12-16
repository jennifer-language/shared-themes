# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * Presentation layers: one theme, resolved for the medium it is shown in.
 *
 * `web` is a reflowing page (grimoire's site, lore's wiki), `slides` a page
 * on a fixed stage (cantrip's slideshow), `print` a PDF, DOCX or ODT. A layer
 * changes only what its medium forces, never the look:
 *
 * - **fonts:** a theme names a role per slot (`sans`, `serif`, `mono`) and
 *   each layer maps it. `web` uses system stacks; `slides` uses stacks whose
 *   widths stay close to Helvetica, so a slide fits the same on every machine
 *   and breaks lines like its PDF; `print` uses the PDF standard-14 fonts
 *   (`officeFont` names their DOCX / ODT equivalents).
 * - **print colours:** paper has no dark mode, so `print` takes the light
 *   scheme for both.
 *
 * A theme's own overrides for a layer (`print.light.codeBg`, ...) are applied
 * before the layer's rules. Last, the code colours are made legible on their
 * code background (`colour.legible`, at the theme's `minContrast`), as cantrip
 * has always drawn them: the default pair falls under AA on most light grounds.
 * @module layer
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use strings;
use lists;

import "./model.j" as model;
import "./colour.j" as colour;

# The web stacks: system faces. Each ends in a generic family, so a host with
# none of the named faces still renders the intended shape.
def const WEB_SANS as string init 'ui-sans-serif, system-ui, -apple-system, "Segoe UI", ' +
    'Roboto, "Helvetica Neue", Arial, sans-serif';
def const WEB_SERIF as string init '"Iowan Old Style", "Palatino Linotype", Palatino, ' +
    '"Book Antiqua", Georgia, ui-serif, serif';
def const WEB_MONO as string init 'ui-monospace, "SF Mono", "JetBrains Mono", ' +
    '"Cascadia Code", Menlo, Consolas, "Liberation Mono", monospace';

# The slides stacks: faces that keep a fixed stage's line breaks close to the
# PDF's Helvetica on every system.
def const SLIDES_SANS as string init "Inter, Helvetica Neue, Helvetica, Arial, sans-serif";
def const SLIDES_SERIF as string init "Iowan Old Style, Palatino, Georgia, serif";
def const SLIDES_MONO as string init "SFMono-Regular, Menlo, Consolas, monospace";

/**
 * Whether a name is a layer.
 * @param name {string} the candidate
 * @return {bool} true for one of `model.LAYERS`
 */
export func isLayer(name as string) as bool {
    return lists.contains(model.LAYERS, $name);
}

/**
 * The font a role stands for in a layer: a CSS stack in `web` and `slides`,
 * a PDF standard-14 font name in `print`.
 * @param layer {string} one of `model.LAYERS`
 * @param role {string} one of `model.ROLES`
 * @return {string} the stack or font name
 * @throws {Error} kind "theme" for an unknown layer or role
 */
export func roleFont(layer as string, role as string) as string {
    checkLayer($layer);
    if (not model.isRole($role)) {
        throw themeError("unknown font role \"" + $role + "\"; known: " +
            strings.join(model.ROLES, ", "));
    }
    if ($layer == "print") {
        match ($role) {
            when "serif" { return "Times-Roman"; }
            when "mono" { return "Courier"; }
        }
        return "Helvetica";
    }
    if ($layer == "slides") {
        match ($role) {
            when "serif" { return SLIDES_SERIF; }
            when "mono" { return SLIDES_MONO; }
        }
        return SLIDES_SANS;
    }
    match ($role) {
        when "serif" { return WEB_SERIF; }
        when "mono" { return WEB_MONO; }
    }
    return WEB_SANS;
}

/**
 * The font a word processor should name for a `print` font, for a DOCX or ODT
 * drawn with the `print` layer. Word and LibreOffice do not know the PDF
 * standard-14 names; these have the same widths (Liberation Sans, Serif and
 * Mono stand in for them on Linux), so a document lays out like its PDF.
 * @param printFont {string} a font `print` gives: `Helvetica`, `Times-Roman`
 *     or `Courier`
 * @return {string} `Arial`, `Times New Roman` or `Courier New`
 * @throws {Error} kind "theme" for any other name
 */
export func officeFont(printFont as string) as string {
    match ($printFont) {
        when "Helvetica" { return "Arial"; }
        when "Times-Roman" { return "Times New Roman"; }
        when "Courier" { return "Courier New"; }
    }
    throw themeError("\"" + $printFont + "\" is not a print font; known: Helvetica, " +
        "Times-Roman, Courier");
}

/**
 * The role a literal CSS font stack falls back to: the generic family it ends
 * in. That is what `print` draws a theme file's own stack with, since a PDF
 * writer has only its standard-14 fonts.
 * @param stack {string} a CSS font stack
 * @return {string} `mono` for one ending in `monospace`, `serif` for one ending
 *     in `serif` (not `sans-serif`), else `sans`
 */
export func roleOfStack(stack as string) as string {
    def parts as list of string init strings.split($stack, ",");
    def last as string init strings.lower(strings.trim($parts[len($parts) - 1]));
    if (strings.endsWith($last, "monospace")) {
        return "mono";
    }
    if (strings.endsWith($last, "serif") and not strings.endsWith($last, "sans-serif")) {
        return "serif";
    }
    return "sans";
}

/**
 * The font a slot's value stands for in a layer. A role is mapped with
 * `roleFont`; a literal stack is used as written in the CSS layers, and by its
 * generic family's role in `print`.
 * @param layer {string} one of `model.LAYERS`
 * @param value {string} a role or a stack
 * @return {string} the stack or font name
 * @throws {Error} kind "theme" for an unknown layer
 */
export func fontFor(layer as string, value as string) as string {
    checkLayer($layer);
    if (model.isRole($value)) {
        return roleFont($layer, $value);
    }
    if ($layer == "print") {
        return roleFont($layer, roleOfStack($value));
    }
    return $value;
}

/**
 * Whether a path names something a layer override may set: `light.<slot>`,
 * `dark.<slot>`, `syntax.light.<token>`, `syntax.dark.<token>` or
 * `fonts.<slot>`, without the layer prefix.
 * @param path {string} the path after `<layer>.`
 * @return {bool} true when an override may set it
 */
export func isOverridePath(path as string) as bool {
    def parts as list of string init strings.split($path, ".");
    if (len($parts) == 2 and ($parts[0] == "light" or $parts[0] == "dark")) {
        return lists.contains(model.SLOTS, $parts[1]);
    }
    if (len($parts) == 2 and $parts[0] == "fonts") {
        return lists.contains(model.FONT_SLOTS, $parts[1]);
    }
    if (len($parts) == 3 and $parts[0] == "syntax") {
        return ($parts[1] == "light" or $parts[1] == "dark") and
            lists.contains(model.SYNTAX_TOKENS, $parts[2]);
    }
    return false;
}

/**
 * Resolve a theme for one layer: its overrides for that layer applied, then
 * the layer's rules, then the code colours made legible and every font slot
 * made concrete.
 * @param t {model.Theme} the theme
 * @param layer {string} one of `model.LAYERS`
 * @return {model.Resolved} the theme as that layer shows it
 * @throws {Error} kind "theme" for an unknown layer or a malformed override
 */
export func forLayer(t as model.Theme, layer as string) as model.Resolved {
    checkLayer($layer);
    def light as model.Palette init $t.light;
    def dark as model.Palette init $t.dark;
    def synLight as model.Syntax init $t.syntaxLight;
    def synDark as model.Syntax init $t.syntaxDark;
    def fonts as model.Fonts init $t.fonts;
    def prefix as string init $layer + ".";
    for (def key in $t.overrides) {
        if (not strings.startsWith($key, $prefix)) {
            continue;
        }
        def path as string init $key[len($prefix)..];
        def value as string init $t.overrides[$key];
        if (not isOverridePath($path)) {
            throw themeError("theme " + $t.name + ": override " + $key + " sets nothing");
        }
        def parts as list of string init strings.split($path, ".");
        match ($parts[0]) {
            when "light" { $light = model.withSlot($light, $parts[1], $value); }
            when "dark" { $dark = model.withSlot($dark, $parts[1], $value); }
            when "fonts" { $fonts = model.withFont($fonts, $parts[1], $value); }
            else {
                if ($parts[1] == "light") {
                    $synLight = model.withToken($synLight, $parts[2], $value);
                } else {
                    $synDark = model.withToken($synDark, $parts[2], $value);
                }
            }
        }
    }
    if ($layer == "print") {
        $dark = $light;
        $synDark = $synLight;
    }
    $synLight = legibleOn($synLight, $light.codeBg, $t.minContrast);
    $synDark = legibleOn($synDark, $dark.codeBg, $t.minContrast);
    return model.Resolved{
        name: $t.name,
        label: $t.label,
        description: $t.description,
        layer: $layer,
        light: $light,
        dark: $dark,
        syntaxLight: $synLight,
        syntaxDark: $synDark,
        fontBody: fontFor($layer, $fonts.body),
        fontHeading: fontFor($layer, $fonts.heading),
        fontMono: fontFor($layer, $fonts.mono),
        radius: $t.radius,
        contentWidth: $t.contentWidth,
        minContrast: $t.minContrast
    };
}

# legibleOn adjusts code colours to a code background that has one colour to
# measure; a translucent background (possible in a theme file) is left as is.
func legibleOn(s as model.Syntax, bg as string, minimum as float) {
    if (not colour.isOpaqueHex($bg)) {
        return $s;
    }
    return colour.legibleSyntax($s, $bg, $minimum);
}

# checkLayer refuses a name that is not a layer.
func checkLayer(layer as string) {
    if (not isLayer($layer)) {
        throw themeError("unknown layer \"" + $layer + "\"; known: " +
            strings.join(model.LAYERS, ", "));
    }
}

# themeError is the error this deck throws for a bad name or value.
func themeError(message as string) {
    return Error{kind: "theme", message: $message, file: "", line: 0, col: 0};
}
