# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `fern` theme: a clean white page with an emerald accent and faintly
 * green surfaces, in the family of `carbon` and `nordic`; by night a
 * green-tinted near-black. Sans throughout.
 * @module fern
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;
import "../syntax.j" as syntax;

/**
 * The theme definition.
 * @return {model.Theme} the `fern` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "fern",
        label: "Fern",
        description: "Clean white with an emerald accent; fresh and calm, sans throughout.",
        light: model.palette(
            "#fbfdfc",
            "#eff6f2",
            "#e2efe7",
            "#d0e2d7",
            "#2a3a32",
            "#56695e",
            "#17271f",
            "#047857",
            "#035e44",
            "#ffffff",
            "#2a3a32",
            "#edf4f0",
            "rgba(4, 120, 87, 0.15)",
            "rgba(23, 39, 31, 0.12)"),
        dark: model.palette(
            "#0f1813",
            "#15211a",
            "#1b2a21",
            "#2b3d32",
            "#d6e6dc",
            "#93ab9c",
            "#eef7f1",
            "#4fd1a0",
            "#7ddcb6",
            "#0f1813",
            "#d6e6dc",
            "#13201a",
            "rgba(79, 209, 160, 0.2)",
            "rgba(0, 0, 0, 0.5)"),
        syntaxLight: syntax.light(),
        syntaxDark: syntax.dark(),
        fonts: model.fonts("sans", "sans", "mono"),
        radius: 6,
        contentWidth: 780,
        minContrast: model.AA,
        overrides: {}
    };
}
