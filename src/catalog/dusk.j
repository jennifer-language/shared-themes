# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `dusk` theme, after Rose Pine (MIT, rosepinetheme.com): muted and
 * elegant, a soho-dusk purple night and its Dawn variant by day, with rose
 * serif headings and pine (by day) or foam (by night) links. Where a Rose
 * Pine colour falls under AA on its ground, a deeper shade of the same hue
 * is used.
 * @module dusk
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;

/**
 * The theme definition.
 * @return {model.Theme} the `dusk` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "dusk",
        label: "Dusk",
        description: "Muted and elegant after Rose Pine: dusk purple, rose headings, pine links.",
        light: model.palette(
            "#faf4ed",
            "#fffaf3",
            "#f2e9e1",
            "#dfdad9",
            "#575279",
            "#625e7f",
            "#8c4a5e",
            "#286983",
            "#1f5470",
            "#faf4ed",
            "#575279",
            "#f2e9e1",
            "rgba(40, 105, 131, 0.16)",
            "rgba(87, 82, 121, 0.14)"),
        dark: model.palette(
            "#191724",
            "#1f1d2e",
            "#26233a",
            "#403d52",
            "#e0def4",
            "#908caa",
            "#ebbcba",
            "#9ccfd8",
            "#b8e0e6",
            "#191724",
            "#e0def4",
            "#1f1d2e",
            "rgba(196, 167, 231, 0.2)",
            "rgba(0, 0, 0, 0.5)"),
        syntaxLight: model.syntax(
            "#9893a5",
            "#286983",
            "#56949f",
            "#d7827e",
            "#ea9d34",
            "#d7827e",
            "#575279",
            "#907aa9",
            "#b4637a",
            "#d7827e"),
        syntaxDark: model.syntax(
            "#6e6a86",
            "#31748f",
            "#9ccfd8",
            "#ebbcba",
            "#f6c177",
            "#ebbcba",
            "#e0def4",
            "#c4a7e7",
            "#eb6f92",
            "#ebbcba"),
        fonts: model.fonts("sans", "serif", "mono"),
        radius: 8,
        contentWidth: 760,
        minContrast: model.AA,
        overrides: {}
    };
}
