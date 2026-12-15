# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `crimson` theme: the academic register. Ivory paper and an oxblood
 * accent by day, deep wine and warm ink by night, serif throughout: a lecture,
 * a paper, a university's slides. The one shipped theme with a red accent.
 * @module crimson
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;
import "../syntax.j" as syntax;

/**
 * The theme definition.
 * @return {model.Theme} the `crimson` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "crimson",
        label: "Crimson",
        description: "Ivory paper and an oxblood accent, serif throughout; the academic register.",
        light: model.palette(
            "#fbf8f3",
            "#f4efe6",
            "#ece4d6",
            "#ddd2c2",
            "#2b2422",
            "#6b5f5a",
            "#4a0e1c",
            "#8b1e2e",
            "#6e1523",
            "#ffffff",
            "#2b2422",
            "#f2ece2",
            "rgba(139, 30, 46, 0.14)",
            "rgba(43, 36, 34, 0.14)"),
        dark: model.palette(
            "#1c1214",
            "#241619",
            "#2d1c20",
            "#43292f",
            "#eadfd8",
            "#b19f9a",
            "#f5e9e2",
            "#e0707f",
            "#ec95a1",
            "#1c1214",
            "#eadfd8",
            "#26181b",
            "rgba(224, 112, 127, 0.22)",
            "rgba(0, 0, 0, 0.5)"),
        syntaxLight: syntax.light(),
        syntaxDark: syntax.dark(),
        fonts: model.fonts("serif", "serif", "mono"),
        radius: 3,
        contentWidth: 720,
        minContrast: model.AA,
        overrides: {}
    };
}
