# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `sage` theme, after Everforest (MIT, sainnhe): soft sage green on
 * warm paper by day and green-grey by night, low glare for long reading.
 * Everforest's light mode is low-contrast by design; its text, muted text,
 * green and aqua are deepened here, in their own hues, to reach AA.
 * @module sage
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;

/**
 * The theme definition.
 * @return {model.Theme} the `sage` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "sage",
        label: "Sage",
        description: "Soft sage green after Everforest: warm paper, green-grey night, low glare.",
        light: model.palette(
            "#fdf6e3",
            "#f4f0d9",
            "#efebd4",
            "#e0dcc7",
            "#435058",
            "#5f6b63",
            "#5c6a00",
            "#1f7a58",
            "#176145",
            "#fdf6e3",
            "#435058",
            "#f4f0d9",
            "rgba(141, 161, 1, 0.16)",
            "rgba(67, 80, 88, 0.14)"),
        dark: model.palette(
            "#2d353b",
            "#343f44",
            "#3d484d",
            "#475258",
            "#d3c6aa",
            "#a8b3aa",
            "#a7c080",
            "#83c092",
            "#a7c080",
            "#2d353b",
            "#d3c6aa",
            "#232a2e",
            "rgba(167, 192, 128, 0.2)",
            "rgba(0, 0, 0, 0.4)"),
        syntaxLight: model.syntax(
            "#939f91",
            "#f85552",
            "#dfa000",
            "#df69ba",
            "#8da101",
            "#df69ba",
            "#5c6a72",
            "#3a94c5",
            "#f57d26",
            "#35a77c"),
        syntaxDark: model.syntax(
            "#859289",
            "#e67e80",
            "#dbbc7f",
            "#d699b6",
            "#a7c080",
            "#d699b6",
            "#d3c6aa",
            "#7fbbb3",
            "#e69875",
            "#83c092"),
        fonts: model.fonts("sans", "sans", "mono"),
        radius: 6,
        contentWidth: 740,
        minContrast: model.AA,
        overrides: {}
    };
}
