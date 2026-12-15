# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `plain` theme, from cantrip. Black on white with a blue accent, and a
 * near-black dark mode with a soft blue: the safe choice for a room you have
 * not seen.
 * @module plain
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;
import "../syntax.j" as syntax;

/**
 * The theme definition.
 * @return {model.Theme} the `plain` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "plain",
        label: "Plain",
        description: "Black on white with a blue accent; the safe choice for a room you have " +
            "not seen.",
        light: model.palette(
            "#ffffff",
            "#f6f7f9",
            "#eef0f3",
            "#c7ccd4",
            "#1a1a1a",
            "#6b7280",
            "#1a4fa0",
            "#1a4fa0",
            "#143d7d",
            "#ffffff",
            "#1a1a1a",
            "#f4f5f7",
            "rgba(26, 79, 160, 0.16)",
            "rgba(26, 26, 26, 0.14)"),
        dark: model.palette(
            "#11131a",
            "#171a23",
            "#1e222d",
            "#3a4154",
            "#e6e8ee",
            "#8b93a7",
            "#7aa2f7",
            "#7aa2f7",
            "#a3bffa",
            "#11131a",
            "#e6e8ee",
            "#1b1f2a",
            "rgba(122, 162, 247, 0.22)",
            "rgba(0, 0, 0, 0.5)"),
        syntaxLight: syntax.light(),
        syntaxDark: syntax.dark(),
        fonts: model.fonts("sans", "sans", "mono"),
        radius: 8,
        contentWidth: 760,
        minContrast: model.AA,
        overrides: {}
    };
}
