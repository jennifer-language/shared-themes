# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `harvest` theme, after Gruvbox (MIT, Pavel Pertsev): retro and warm,
 * cream paper by day and a warm brown-grey by night, orange headings and
 * blue links. Where a Gruvbox colour falls under AA on its ground, a darker
 * or lighter shade of the same hue is used.
 * @module harvest
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;

/**
 * The theme definition.
 * @return {model.Theme} the `harvest` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "harvest",
        label: "Harvest",
        description: "Retro and warm after Gruvbox: cream paper, warm dark, orange and blue.",
        light: model.palette(
            "#fbf1c7",
            "#f2e5bc",
            "#ebdbb2",
            "#d5c4a1",
            "#3c3836",
            "#665c54",
            "#af3a03",
            "#076678",
            "#05505e",
            "#fbf1c7",
            "#3c3836",
            "#f2e5bc",
            "rgba(175, 58, 3, 0.14)",
            "rgba(60, 56, 54, 0.16)"),
        dark: model.palette(
            "#282828",
            "#32302f",
            "#3c3836",
            "#504945",
            "#ebdbb2",
            "#a89984",
            "#fe8019",
            "#83a598",
            "#a3c1b6",
            "#282828",
            "#ebdbb2",
            "#1d2021",
            "rgba(254, 128, 25, 0.22)",
            "rgba(0, 0, 0, 0.5)"),
        syntaxLight: model.syntax(
            "#928374",
            "#9d0006",
            "#b57614",
            "#8f3f71",
            "#79740e",
            "#8f3f71",
            "#076678",
            "#427b58",
            "#af3a03",
            "#427b58"),
        syntaxDark: model.syntax(
            "#928374",
            "#fb4934",
            "#fabd2f",
            "#d3869b",
            "#b8bb26",
            "#d3869b",
            "#83a598",
            "#8ec07c",
            "#fe8019",
            "#8ec07c"),
        fonts: model.fonts("sans", "sans", "mono"),
        radius: 4,
        contentWidth: 760,
        minContrast: model.AA,
        overrides: {}
    };
}
