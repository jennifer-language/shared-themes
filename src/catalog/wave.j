# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `wave` theme, after Kanagawa (MIT, rebelot), itself after Hokusai's
 * The Great Wave off Kanagawa: ink-indigo night and washi-yellow paper by
 * day (its Lotus variant), wave-blue serif headings and persimmon links.
 * Where a Kanagawa colour falls under AA on its ground, a deeper or lighter
 * shade of the same hue is used.
 * @module wave
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;

/**
 * The theme definition.
 * @return {model.Theme} the `wave` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "wave",
        label: "Wave",
        description: "After Hokusai's Great Wave and Kanagawa: ink indigo, washi paper, persimmon.",
        light: model.palette(
            "#f2ecbc",
            "#e5ddb0",
            "#e7dba0",
            "#d5cea3",
            "#545464",
            "#5b5b54",
            "#43436c",
            "#9a5200",
            "#7a4100",
            "#f2ecbc",
            "#545464",
            "#e5ddb0",
            "rgba(77, 105, 155, 0.18)",
            "rgba(84, 84, 100, 0.16)"),
        dark: model.palette(
            "#1f1f28",
            "#2a2a37",
            "#363646",
            "#54546d",
            "#dcd7ba",
            "#a097b6",
            "#7e9cd8",
            "#ffa066",
            "#ffb98c",
            "#1f1f28",
            "#dcd7ba",
            "#16161d",
            "rgba(126, 156, 216, 0.22)",
            "rgba(0, 0, 0, 0.5)"),
        syntaxLight: model.syntax(
            "#8a8980",
            "#624c83",
            "#597b75",
            "#cc6d00",
            "#6f894e",
            "#b35b79",
            "#545464",
            "#77713f",
            "#4e8ca2",
            "#4d699b"),
        syntaxDark: model.syntax(
            "#727169",
            "#957fb8",
            "#7aa89f",
            "#ffa066",
            "#98bb6c",
            "#d27e99",
            "#dcd7ba",
            "#e6c384",
            "#7fb4ca",
            "#7e9cd8"),
        fonts: model.fonts("sans", "serif", "mono"),
        radius: 4,
        contentWidth: 760,
        minContrast: model.AA,
        overrides: {}
    };
}
