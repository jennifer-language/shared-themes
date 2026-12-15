# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The theme model: what a theme is, independent of any app or medium.
 *
 * A `Theme` is a light and a dark `Palette`, a light and a dark `Syntax` (the
 * code colours), three font slots, two metrics, the contrast its text keeps,
 * and sparse overrides per presentation layer. `layer.forLayer` turns it into
 * a `Resolved` theme for one medium (web pages, slides, print).
 *
 * This module imports nothing else of the deck, so every other module can
 * import it without a cycle. Consumers never write these structs as literals:
 * at the deck's floor a literal must name every field, so a new field would
 * break them. They get themes from `themes.byName`, `themes.resolve` and
 * `themes.forLayer`.
 * @module model
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use lists;
use strings;

/**
 * One colour scheme. Every field is a CSS colour, and every field is
 * required: a theme that forgot one would render a broken mode.
 * @field bg {string} the page background
 * @field surface {string} raised surfaces: sidebars, code blocks, cards
 * @field surfaceAlt {string} hover and zebra-stripe fills
 * @field border {string} hairline rules and outlines, the rule down a quote
 * @field text {string} body text
 * @field muted {string} secondary text: captions, breadcrumbs, metadata
 * @field heading {string} heading text
 * @field accent {string} links, the active item, focus rings
 * @field accentHover {string} the accent under a pointer
 * @field onAccent {string} text drawn on top of an accent fill
 * @field codeText {string} code text
 * @field codeBg {string} inline-code and code-block background
 * @field selection {string} the text-selection highlight
 * @field shadow {string} the shadow colour, including its alpha
 */
export def struct Palette {
    bg as string,
    surface as string,
    surfaceAlt as string,
    border as string,
    text as string,
    muted as string,
    heading as string,
    accent as string,
    accentHover as string,
    onAccent as string,
    codeText as string,
    codeBg as string,
    selection as string,
    shadow as string
};

/**
 * The colours of code tokens. The field names avoid the keywords `type` and
 * `string`; the CSS properties and theme-file keys use the short names
 * (`type`, `string`), see `SYNTAX_TOKENS`.
 * @field comment {string} comments and `meta` (prompts, preprocessor lines)
 * @field keyword {string} keywords and markup tag names
 * @field typeName {string} type names
 * @field literal {string} `true`, `false`, `null` and the like
 * @field quoted {string} string literals
 * @field number {string} numbers
 * @field variable {string} variables
 * @field symbol {string} constants, keys and markup attributes
 * @field builtin {string} built-ins and library prefixes
 * @field title {string} called or defined functions, and sections
 */
export def struct Syntax {
    comment as string,
    keyword as string,
    typeName as string,
    literal as string,
    quoted as string,
    number as string,
    variable as string,
    symbol as string,
    builtin as string,
    title as string
};

/**
 * The three font slots. Each holds a role (`sans`, `serif` or `mono`), which
 * every layer maps to its own stack or PDF font, or a literal CSS font stack,
 * which the CSS layers use as written.
 * @field body {string} running text
 * @field heading {string} headings
 * @field mono {string} code
 */
export def struct Fonts {
    body as string,
    heading as string,
    mono as string
};

/**
 * A complete theme.
 * @field name {string} the identifier an app's configuration names
 * @field label {string} the human-readable name
 * @field description {string} a one-line summary
 * @field light {Palette} the light scheme
 * @field dark {Palette} the dark scheme
 * @field syntaxLight {Syntax} the code colours on the light scheme
 * @field syntaxDark {Syntax} the code colours on the dark scheme
 * @field fonts {Fonts} the three font slots
 * @field radius {int} the corner radius, in pixels
 * @field contentWidth {int} the measure of a text column, in pixels
 * @field minContrast {float} the contrast ratio text keeps against its
 *     background: `AA` (4.5) or `AAA` (7.0)
 * @field overrides {map of string to string} per-layer values, keyed
 *     `<layer>.<path>`, e.g. `print.light.codeBg` or `slides.fonts.body`; see
 *     `OVERRIDE_PATHS`
 */
export def struct Theme {
    name as string,
    label as string,
    description as string,
    light as Palette,
    dark as Palette,
    syntaxLight as Syntax,
    syntaxDark as Syntax,
    fonts as Fonts,
    radius as int,
    contentWidth as int,
    minContrast as float,
    overrides as map of string to string
};

/**
 * A theme flattened for one layer: every value concrete, every font a CSS
 * stack (or, in the `print` layer, a PDF standard-14 font name).
 * @field name {string} the theme's name
 * @field label {string} the theme's label
 * @field description {string} the theme's description
 * @field layer {string} the layer it was resolved for
 * @field light {Palette} the light scheme
 * @field dark {Palette} the dark scheme
 * @field syntaxLight {Syntax} the code colours on the light scheme
 * @field syntaxDark {Syntax} the code colours on the dark scheme
 * @field fontBody {string} the body font
 * @field fontHeading {string} the heading font
 * @field fontMono {string} the code font
 * @field radius {int} the corner radius, in pixels
 * @field contentWidth {int} the measure, in pixels
 * @field minContrast {float} the contrast ratio text keeps
 */
export def struct Resolved {
    name as string,
    label as string,
    description as string,
    layer as string,
    light as Palette,
    dark as Palette,
    syntaxLight as Syntax,
    syntaxDark as Syntax,
    fontBody as string,
    fontHeading as string,
    fontMono as string,
    radius as int,
    contentWidth as int,
    minContrast as float
};

/**
 * A self-hosted font face a theme file brings (`[[font]]`).
 * @field family {string} the family name a font stack uses
 * @field file {string} the font file, relative to the theme file
 * @field weight {string} the CSS `font-weight` range, `""` to leave it out
 * @field stretch {string} the CSS `font-stretch` range, `""` to leave it out
 * @field style {string} the CSS `font-style`, `normal` unless given
 */
export def struct FontFace {
    family as string,
    file as string,
    weight as string,
    stretch as string,
    style as string
};

/** The contrast ratio of WCAG 2 level AA for normal text. */
export def const AA as float init 4.5;

/** The contrast ratio of WCAG 2 level AAA for normal text. */
export def const AAA as float init 7.0;

/** The presentation layers, in the order the docs list them. */
export def const LAYERS as list of string init ["web", "slides", "print"];

/** The font roles a font slot may name. */
export def const ROLES as list of string init ["sans", "serif", "mono"];

/** The font slots, as theme files and override paths name them. */
export def const FONT_SLOTS as list of string init ["body", "heading", "mono"];

/** The palette slots, in the order `Palette` declares them. */
export def const SLOTS as list of string init [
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
    "shadow"
];

/**
 * The code tokens by their short names, the ones CSS properties and theme
 * files use, in the order `Syntax` declares them.
 */
export def const SYNTAX_TOKENS as list of string init [
    "comment",
    "keyword",
    "type",
    "literal",
    "string",
    "number",
    "variable",
    "symbol",
    "builtin",
    "title"
];

/**
 * Build a palette from its fourteen colours, in the order `Palette` declares
 * them. A positional builder keeps a theme file readable as a colour table.
 * @param bg {string} the page background
 * @param surface {string} raised surfaces
 * @param surfaceAlt {string} hover and stripe fills
 * @param border {string} hairlines
 * @param text {string} body text
 * @param muted {string} secondary text
 * @param heading {string} heading text
 * @param accent {string} links and active state
 * @param accentHover {string} the hovered accent
 * @param onAccent {string} text on an accent fill
 * @param codeText {string} code text
 * @param codeBg {string} code background
 * @param selection {string} the selection highlight
 * @param shadow {string} the shadow colour
 * @return {Palette} the palette
 */
export func palette(
    bg as string,
    surface as string,
    surfaceAlt as string,
    border as string,
    text as string,
    muted as string,
    heading as string,
    accent as string,
    accentHover as string,
    onAccent as string,
    codeText as string,
    codeBg as string,
    selection as string,
    shadow as string) as Palette {
    return Palette{
        bg: $bg,
        surface: $surface,
        surfaceAlt: $surfaceAlt,
        border: $border,
        text: $text,
        muted: $muted,
        heading: $heading,
        accent: $accent,
        accentHover: $accentHover,
        onAccent: $onAccent,
        codeText: $codeText,
        codeBg: $codeBg,
        selection: $selection,
        shadow: $shadow
    };
}

/**
 * Build a set of code colours from its ten colours, in the order `Syntax`
 * declares them.
 * @param comment {string} comments
 * @param keyword {string} keywords
 * @param typeName {string} type names
 * @param literal {string} literals
 * @param quoted {string} strings
 * @param number {string} numbers
 * @param variable {string} variables
 * @param symbol {string} symbols
 * @param builtin {string} built-ins
 * @param title {string} function names
 * @return {Syntax} the code colours
 */
export func syntax(
    comment as string,
    keyword as string,
    typeName as string,
    literal as string,
    quoted as string,
    number as string,
    variable as string,
    symbol as string,
    builtin as string,
    title as string) as Syntax {
    return Syntax{
        comment: $comment,
        keyword: $keyword,
        typeName: $typeName,
        literal: $literal,
        quoted: $quoted,
        number: $number,
        variable: $variable,
        symbol: $symbol,
        builtin: $builtin,
        title: $title
    };
}

/**
 * Build the three font slots.
 * @param body {string} a role or a stack for running text
 * @param heading {string} a role or a stack for headings
 * @param mono {string} a role or a stack for code
 * @return {Fonts} the font slots
 */
export func fonts(body as string, heading as string, mono as string) as Fonts {
    return Fonts{body: $body, heading: $heading, mono: $mono};
}

/**
 * Read a palette slot by name.
 * @param p {Palette} the palette
 * @param slot {string} one of `SLOTS`
 * @return {string} the colour
 * @throws {Error} kind "theme" for an unknown slot
 */
export func slotOf(p as Palette, slot as string) as string {
    match ($slot) {
        when "bg" { return $p.bg; }
        when "surface" { return $p.surface; }
        when "surfaceAlt" { return $p.surfaceAlt; }
        when "border" { return $p.border; }
        when "text" { return $p.text; }
        when "muted" { return $p.muted; }
        when "heading" { return $p.heading; }
        when "accent" { return $p.accent; }
        when "accentHover" { return $p.accentHover; }
        when "onAccent" { return $p.onAccent; }
        when "codeText" { return $p.codeText; }
        when "codeBg" { return $p.codeBg; }
        when "selection" { return $p.selection; }
        when "shadow" { return $p.shadow; }
    }
    throw unknown("palette slot", $slot, SLOTS);
}

/**
 * Set a palette slot by name.
 * @param p {Palette} the palette
 * @param slot {string} one of `SLOTS`
 * @param colour {string} the new colour
 * @return {Palette} the palette with that slot replaced
 * @throws {Error} kind "theme" for an unknown slot
 */
export func withSlot(p as Palette, slot as string, colour as string) as Palette {
    def out as Palette init $p;
    match ($slot) {
        when "bg" { $out.bg = $colour; }
        when "surface" { $out.surface = $colour; }
        when "surfaceAlt" { $out.surfaceAlt = $colour; }
        when "border" { $out.border = $colour; }
        when "text" { $out.text = $colour; }
        when "muted" { $out.muted = $colour; }
        when "heading" { $out.heading = $colour; }
        when "accent" { $out.accent = $colour; }
        when "accentHover" { $out.accentHover = $colour; }
        when "onAccent" { $out.onAccent = $colour; }
        when "codeText" { $out.codeText = $colour; }
        when "codeBg" { $out.codeBg = $colour; }
        when "selection" { $out.selection = $colour; }
        when "shadow" { $out.shadow = $colour; }
        else { throw unknown("palette slot", $slot, SLOTS); }
    }
    return $out;
}

/**
 * Read a code colour by its short name.
 * @param s {Syntax} the code colours
 * @param token {string} one of `SYNTAX_TOKENS`
 * @return {string} the colour
 * @throws {Error} kind "theme" for an unknown token
 */
export func tokenOf(s as Syntax, token as string) as string {
    match ($token) {
        when "comment" { return $s.comment; }
        when "keyword" { return $s.keyword; }
        when "type" { return $s.typeName; }
        when "literal" { return $s.literal; }
        when "string" { return $s.quoted; }
        when "number" { return $s.number; }
        when "variable" { return $s.variable; }
        when "symbol" { return $s.symbol; }
        when "builtin" { return $s.builtin; }
        when "title" { return $s.title; }
    }
    throw unknown("code token", $token, SYNTAX_TOKENS);
}

/**
 * Set a code colour by its short name.
 * @param s {Syntax} the code colours
 * @param token {string} one of `SYNTAX_TOKENS`
 * @param colour {string} the new colour
 * @return {Syntax} the code colours with that token replaced
 * @throws {Error} kind "theme" for an unknown token
 */
export func withToken(s as Syntax, token as string, colour as string) as Syntax {
    def out as Syntax init $s;
    match ($token) {
        when "comment" { $out.comment = $colour; }
        when "keyword" { $out.keyword = $colour; }
        when "type" { $out.typeName = $colour; }
        when "literal" { $out.literal = $colour; }
        when "string" { $out.quoted = $colour; }
        when "number" { $out.number = $colour; }
        when "variable" { $out.variable = $colour; }
        when "symbol" { $out.symbol = $colour; }
        when "builtin" { $out.builtin = $colour; }
        when "title" { $out.title = $colour; }
        else { throw unknown("code token", $token, SYNTAX_TOKENS); }
    }
    return $out;
}

/**
 * Read a font slot by name.
 * @param f {Fonts} the font slots
 * @param slot {string} one of `FONT_SLOTS`
 * @return {string} the role or stack
 * @throws {Error} kind "theme" for an unknown slot
 */
export func fontOf(f as Fonts, slot as string) as string {
    match ($slot) {
        when "body" { return $f.body; }
        when "heading" { return $f.heading; }
        when "mono" { return $f.mono; }
    }
    throw unknown("font slot", $slot, FONT_SLOTS);
}

/**
 * Set a font slot by name.
 * @param f {Fonts} the font slots
 * @param slot {string} one of `FONT_SLOTS`
 * @param value {string} a role or a stack
 * @return {Fonts} the font slots with that one replaced
 * @throws {Error} kind "theme" for an unknown slot
 */
export func withFont(f as Fonts, slot as string, value as string) as Fonts {
    def out as Fonts init $f;
    match ($slot) {
        when "body" { $out.body = $value; }
        when "heading" { $out.heading = $value; }
        when "mono" { $out.mono = $value; }
        else { throw unknown("font slot", $slot, FONT_SLOTS); }
    }
    return $out;
}

/**
 * Whether a font slot's value is a role rather than a literal stack.
 * @param value {string} the slot's value
 * @return {bool} true for `sans`, `serif` or `mono`
 */
export func isRole(value as string) as bool {
    return lists.contains(ROLES, $value);
}

# themeError is the error this deck throws for a bad name or value.
func themeError(message as string) {
    return Error{kind: "theme", message: $message, file: "", line: 0, col: 0};
}

# unknown builds the error for a name outside a known set.
func unknown(what as string, name as string, known as list of string) {
    return themeError("unknown " + $what + " \"" + $name + "\"; known: " +
        strings.join($known, ", "));
}
