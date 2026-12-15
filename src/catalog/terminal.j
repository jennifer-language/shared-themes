# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `terminal` theme. Monospace for body, headings, and code alike, with a phosphor-green accent
 * and square corners - a console rendered as a website. Best for command
 * references and anything already dense with code.
 * @module terminal
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;
import "../syntax.j" as syntax;

/**
 * The theme definition.
 * @return {model.Theme} the `terminal` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "terminal",
        label: "Terminal",
        description: "Monospace everywhere with a phosphor-green accent; a console in a browser.",
        light: model.palette(
            "#fcfdfb",
            "#f1f4ee",
            "#e5eae0",
            "#d3dbcc",
            "#2c3329",
            "#6b7566",
            "#131912",
            "#2f7d32",
            "#245f26",
            "#f4fbf3",
            "#2c3329",
            "#f1f4ee",
            "rgba(47, 125, 50, 0.18)",
            "rgba(19, 25, 18, 0.16)"),
        dark: model.palette(
            "#07090a",
            "#0d1113",
            "#141a1c",
            "#1f272a",
            "#b9e6c2",
            "#6f8f78",
            "#d8ffe0",
            "#35e06a",
            "#62f08e",
            "#032009",
            "#b9e6c2",
            "#0a0d0f",
            "rgba(53, 224, 106, 0.20)",
            "rgba(0, 0, 0, 0.75)"),
        syntaxLight: syntax.light(),
        syntaxDark: syntax.dark(),
        fonts: model.fonts("mono", "mono", "mono"),
        radius: 2,
        contentWidth: 820,
        minContrast: model.AA,
        overrides: {}
    };
}
