# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The shared themes of Jennifer's own apps: the entry module an app imports
 * with `import "@jennifer/themes/";`.
 *
 * An app names a theme in its configuration, a shipped one (`nordic`) or a
 * theme file (`theme/house.toml`). `resolve` turns that into a theme, and
 * `forLayer` into concrete values for the app's medium (`web`, `slides`,
 * `print`), which the app draws with directly (a PDF) or as CSS custom
 * properties (`css.stylesheet`, or the rows in `css.j` for an app that keeps
 * its own selectors). To name a type, import `@jennifer/themes/model.j` too.
 *
 * Every theme is shown at `SITE`: colours, fonts, contrast and screenshots.
 * @module themes
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
use lists;
use strings;

import "./model.j" as model;
import "./catalog.j" as catalog;
import "./layer.j" as layer;
import "./themefile.j" as themefile;

/** The themes site: one page per theme, the theme-file format, a guide. */
export def const SITE as string init "https://jennifer-language.github.io/shared-themes/";

/**
 * Every shipped theme. An app names its own default theme rather than relying
 * on this order.
 * @return {list of model.Theme} the themes
 */
export func all() as list of model.Theme {
    return catalog.all();
}

/**
 * The names of the shipped themes, alphabetically.
 * @return {list of string} the theme names
 */
export func names() as list of string {
    def out as list of string;
    for (def t in catalog.all()) {
        $out[] = $t.name;
    }
    return lists.sort($out);
}

/**
 * Whether a theme of that name is shipped.
 * @param name {string} the theme name
 * @return {bool} true when `byName` finds it
 */
export func has(name as string) as bool {
    return lists.contains(names(), $name);
}

/**
 * A shipped theme by name.
 * @param name {string} the theme name
 * @return {model.Theme} the theme
 * @throws {Error} kind "theme" when no shipped theme has that name
 */
export func byName(name as string) as model.Theme {
    for (def t in catalog.all()) {
        if ($t.name == $name) {
            return $t;
        }
    }
    throw Error{
        kind: "theme",
        message: "unknown theme \"" + $name + "\"; known: " + strings.join(names(), ", "),
        file: "",
        line: 0,
        col: 0
    };
}

/**
 * The theme a configuration setting names, with a theme file's extras. A name
 * is looked up among the shipped themes; a setting ending in `.toml` is a
 * theme file, read on top of the shipped theme it `extends`.
 * @param spec {string} a shipped theme's name, or a theme file's path
 * @param defaultBase {string} what a theme file extends when it names nothing:
 *     the app's default theme
 * @return {themefile.Loaded} the theme, and for a file its directory,
 *     stylesheets, files and font faces (empty for a shipped theme)
 * @throws {Error} kind "theme" for an unknown name or an unusable file
 */
export func resolve(spec as string, defaultBase as string) as themefile.Loaded {
    if (themefile.isFile($spec)) {
        return themefile.load($spec, $defaultBase);
    }
    return themefile.Loaded{
        theme: byName($spec),
        dir: "",
        stylesheet: "",
        layerStylesheets: {},
        files: [],
        faces: []
    };
}

/**
 * A theme resolved for one layer. See `layer.forLayer`.
 * @param t {model.Theme} the theme
 * @param name {string} one of `model.LAYERS`: `web`, `slides`, `print`
 * @return {model.Resolved} the theme as that layer shows it
 * @throws {Error} kind "theme" for an unknown layer
 */
export func forLayer(t as model.Theme, name as string) as model.Resolved {
    return layer.forLayer($t, $name);
}

/**
 * The font a DOCX or ODT names for a `print` font. See `layer.officeFont`.
 * @param printFont {string} `Helvetica`, `Times-Roman` or `Courier`
 * @return {string} `Arial`, `Times New Roman` or `Courier New`
 * @throws {Error} kind "theme" for any other name
 */
export func officeFont(printFont as string) as string {
    return layer.officeFont($printFont);
}

/**
 * The address of a shipped theme's page on the themes site.
 * @param name {string} the theme name
 * @return {string} the page's URL
 */
export func pageUrl(name as string) as string {
    return SITE + "themes/" + $name + ".html";
}

/**
 * One line per shipped theme, alphabetically, for an app's `themes` command:
 * `name - Label: description`.
 * @return {list of string} the lines
 */
export func catalogLines() as list of string {
    def out as list of string;
    for (def t in catalog.all()) {
        $out[] = $t.name + " - " + $t.label + ": " + $t.description;
    }
    return lists.sort($out);
}
