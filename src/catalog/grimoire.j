# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `grimoire` theme, grimoire's default. Warm parchment and ink by day, a
 * dim lamp-lit study by night, with a rust accent and old-style serif headings
 * over a sans body.
 * @module grimoire
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;
import "../syntax.j" as syntax;

/**
 * The theme definition.
 * @return {model.Theme} the `grimoire` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "grimoire",
        label: "Grimoire",
        description: "Warm parchment and ink with a rust accent; serif headings.",
        light: model.palette(
            "#fbf7f0",
            "#f4ede1",
            "#ece2d2",
            "#ded1bd",
            "#3a332b",
            "#7a6f60",
            "#241f19",
            "#a8531f",
            "#8a4218",
            "#fff8ef",
            "#4a4038",
            "#f3ece0",
            "rgba(168, 83, 31, 0.20)",
            "rgba(60, 44, 24, 0.18)"),
        dark: model.palette(
            "#171412",
            "#1f1b18",
            "#2a2521",
            "#372f29",
            "#ddd3c6",
            "#9b8e7e",
            "#f5ede1",
            "#e8974e",
            "#f4b071",
            "#221709",
            "#ddd3c6",
            "#1c1917",
            "rgba(232, 151, 78, 0.25)",
            "rgba(0, 0, 0, 0.60)"),
        syntaxLight: syntax.light(),
        syntaxDark: syntax.dark(),
        fonts: model.fonts("sans", "serif", "mono"),
        radius: 7,
        contentWidth: 760,
        minContrast: model.AA,
        overrides: {}
    };
}
