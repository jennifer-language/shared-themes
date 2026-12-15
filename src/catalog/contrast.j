# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `contrast` theme, from cantrip. Pure white and black with a deep-blue
 * accent by day, pure black and white with a yellow one by night: for a bad
 * projector in a bright room. Its text keeps WCAG AAA (7:1) where the other
 * themes keep AA, and it prints its code on a lighter shade than the screen
 * uses, so the black code text reads on paper.
 * @module contrast
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;

/**
 * The theme definition.
 * @return {model.Theme} the `contrast` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "contrast",
        label: "Contrast",
        description: "Pure black and white with a deep-blue or yellow accent; for a bad " +
            "projector in a bright room.",
        light: model.palette(
            "#ffffff",
            "#f5f5f5",
            "#ebebeb",
            "#5a5a5a",
            "#000000",
            "#3c3c3c",
            "#0033b3",
            "#0033b3",
            "#002080",
            "#ffffff",
            "#000000",
            "#ececec",
            "rgba(0, 51, 179, 0.2)",
            "rgba(0, 0, 0, 0.3)"),
        dark: model.palette(
            "#000000",
            "#0d0d0d",
            "#1a1a1a",
            "#5a5a5a",
            "#ffffff",
            "#c8c8c8",
            "#ffd400",
            "#ffd400",
            "#ffe566",
            "#000000",
            "#ffffff",
            "#141414",
            "rgba(255, 212, 0, 0.3)",
            "rgba(0, 0, 0, 0.6)"),
        syntaxLight: model.syntax(
            "#4a4a4a",
            "#0000b0",
            "#00566e",
            "#8a2a00",
            "#005f00",
            "#8a2a00",
            "#9a004a",
            "#5e3c00",
            "#5e3c00",
            "#0035a0"),
        syntaxDark: model.syntax(
            "#c8c8c8",
            "#ffe14d",
            "#5fe3ff",
            "#ffa657",
            "#8dff8d",
            "#ffa657",
            "#ff9ecb",
            "#ffd27f",
            "#ffd27f",
            "#8cc8ff"),
        fonts: model.fonts("sans", "sans", "mono"),
        radius: 8,
        contentWidth: 760,
        minContrast: model.AAA,
        overrides: {"print.light.codeBg": "#f0f0f0"}
    };
}
