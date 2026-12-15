# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `pastel` theme, after Catppuccin (MIT, catppuccin.com): its Latte
 * flavour by day and its Mocha flavour by night, soft pastels on cool grey,
 * with the mauve accent for headings and links and rounder corners than any
 * other theme. Where a Catppuccin colour falls under AA on its ground (the
 * muted text of Latte), the next darker shade of the palette is used.
 * @module pastel
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;

/**
 * The theme definition.
 * @return {model.Theme} the `pastel` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "pastel",
        label: "Pastel",
        description: "Soft pastels after Catppuccin: latte by day, mocha by night, a mauve " +
            "accent.",
        light: model.palette(
            "#eff1f5",
            "#e6e9ef",
            "#dce0e8",
            "#ccd0da",
            "#4c4f69",
            "#5c5f77",
            "#8839ef",
            "#8839ef",
            "#7021d8",
            "#eff1f5",
            "#4c4f69",
            "#e6e9ef",
            "rgba(136, 57, 239, 0.16)",
            "rgba(76, 79, 105, 0.14)"),
        dark: model.palette(
            "#1e1e2e",
            "#181825",
            "#313244",
            "#45475a",
            "#cdd6f4",
            "#a6adc8",
            "#cba6f7",
            "#cba6f7",
            "#b4befe",
            "#1e1e2e",
            "#cdd6f4",
            "#181825",
            "rgba(203, 166, 247, 0.22)",
            "rgba(0, 0, 0, 0.5)"),
        syntaxLight: model.syntax(
            "#7c7f93",
            "#8839ef",
            "#df8e1d",
            "#fe640b",
            "#40a02b",
            "#fe640b",
            "#4c4f69",
            "#e64553",
            "#d20f39",
            "#1e66f5"),
        syntaxDark: model.syntax(
            "#9399b2",
            "#cba6f7",
            "#f9e2af",
            "#fab387",
            "#a6e3a1",
            "#fab387",
            "#cdd6f4",
            "#eba0ac",
            "#f38ba8",
            "#89b4fa"),
        fonts: model.fonts("sans", "sans", "mono"),
        radius: 10,
        contentWidth: 760,
        minContrast: model.AA,
        overrides: {}
    };
}
