# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `spectrum` theme: safe for colour-vision deficiencies. Neutral light
 * and dark grounds; the accent and the code colours come from the Okabe-Ito
 * palette (Okabe and Ito, "Color Universal Design", 2002), whose eight
 * colours stay apart for people with protanopia, deuteranopia and
 * tritanopia. On the light ground the code colours are darkened to reach AA,
 * which keeps their hue.
 * @module spectrum
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;

/**
 * The theme definition.
 * @return {model.Theme} the `spectrum` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "spectrum",
        label: "Spectrum",
        description: "Neutral grounds, Okabe-Ito accent and code colours; safe for colour-blind " +
            "readers.",
        light: model.palette(
            "#ffffff",
            "#f5f6f8",
            "#eceef2",
            "#d0d4dc",
            "#1f2328",
            "#59636e",
            "#0b1a2a",
            "#0072b2",
            "#005a8c",
            "#ffffff",
            "#1f2328",
            "#f5f6f8",
            "rgba(0, 114, 178, 0.16)",
            "rgba(31, 35, 40, 0.12)"),
        dark: model.palette(
            "#121417",
            "#181b1f",
            "#20242a",
            "#363c45",
            "#e6e8eb",
            "#9aa3ad",
            "#f5f7fa",
            "#56b4e9",
            "#7cc6ef",
            "#121417",
            "#e6e8eb",
            "#1a1d22",
            "rgba(86, 180, 233, 0.22)",
            "rgba(0, 0, 0, 0.5)"),
        syntaxLight: model.syntax(
            "#6e7781",
            "#0072b2",
            "#009e73",
            "#cc79a7",
            "#d55e00",
            "#cc79a7",
            "#1f2328",
            "#e69f00",
            "#56b4e9",
            "#9a5b00"),
        syntaxDark: model.syntax(
            "#8b949e",
            "#56b4e9",
            "#009e73",
            "#cc79a7",
            "#e69f00",
            "#cc79a7",
            "#e6e8eb",
            "#f0e442",
            "#0072b2",
            "#d55e00"),
        fonts: model.fonts("sans", "sans", "mono"),
        radius: 6,
        contentWidth: 760,
        minContrast: model.AA,
        overrides: {}
    };
}
