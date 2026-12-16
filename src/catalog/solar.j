# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `solar` theme, from cantrip. The Solarized grounds, warm cream by day and
 * deep teal by night, with the palette's gold as the accent and its accents
 * as the code colours, the same in both modes. On cream the gold and the grey
 * are deepened to reach AA, and the accent carries cream text.
 * @module solar
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;

/**
 * The theme definition.
 * @return {model.Theme} the `solar` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "solar",
        label: "Solar",
        description: "The Solarized grounds, warm light and deep dark, with a gold accent.",
        light: model.palette(
            "#fdf6e3",
            "#f5eedb",
            "#eee8d5",
            "#d3cbb7",
            "#073642",
            "#5e747c",
            "#936900",
            "#936900",
            "#6f4d00",
            "#fdf6e3",
            "#073642",
            "#eee8d5",
            "rgba(181, 137, 0, 0.18)",
            "rgba(7, 54, 66, 0.14)"),
        dark: model.palette(
            "#002b36",
            "#053340",
            "#073642",
            "#2f505a",
            "#eee8d5",
            "#93a1a1",
            "#b58900",
            "#b58900",
            "#d4a51a",
            "#002b36",
            "#eee8d5",
            "#073642",
            "rgba(181, 137, 0, 0.25)",
            "rgba(0, 0, 0, 0.5)"),
        syntaxLight: model.syntax(
            "#93a1a1",
            "#859900",
            "#b58900",
            "#2aa198",
            "#2aa198",
            "#d33682",
            "#268bd2",
            "#cb4b16",
            "#dc322f",
            "#268bd2"),
        syntaxDark: model.syntax(
            "#839496",
            "#859900",
            "#b58900",
            "#2aa198",
            "#2aa198",
            "#d33682",
            "#268bd2",
            "#cb4b16",
            "#dc322f",
            "#268bd2"),
        fonts: model.fonts("sans", "sans", "mono"),
        radius: 8,
        contentWidth: 760,
        minContrast: model.AA,
        overrides: {}
    };
}
