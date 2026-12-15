# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `newsprint` theme: no colour at all. Ink on off-white, grey rules, a
 * serif body; links are told apart by their underline, not by a hue, and code
 * by shades of grey. It prints the same on a black-and-white printer or a
 * photocopier as on screen, and keeps WCAG AAA (7:1) like `contrast`, only
 * quieter.
 * @module newsprint
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;

/**
 * The theme definition.
 * @return {model.Theme} the `newsprint` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "newsprint",
        label: "Newsprint",
        description: "Ink on off-white, no colour at all, serif; prints the same in black and " +
            "white.",
        light: model.palette(
            "#fafaf8",
            "#f0f0ee",
            "#e6e6e3",
            "#c8c8c4",
            "#1a1a1a",
            "#4d4d4d",
            "#000000",
            "#1a1a1a",
            "#4a4a4a",
            "#fafaf8",
            "#1a1a1a",
            "#efefec",
            "rgba(0, 0, 0, 0.12)",
            "rgba(0, 0, 0, 0.12)"),
        dark: model.palette(
            "#141414",
            "#1c1c1c",
            "#242424",
            "#3c3c3c",
            "#e6e6e6",
            "#b3b3b3",
            "#ffffff",
            "#e6e6e6",
            "#ffffff",
            "#141414",
            "#e6e6e6",
            "#1e1e1e",
            "rgba(255, 255, 255, 0.14)",
            "rgba(0, 0, 0, 0.6)"),
        syntaxLight: model.syntax(
            "#595959",
            "#000000",
            "#262626",
            "#3a3a3a",
            "#404040",
            "#3a3a3a",
            "#1a1a1a",
            "#333333",
            "#262626",
            "#000000"),
        syntaxDark: model.syntax(
            "#a6a6a6",
            "#ffffff",
            "#e0e0e0",
            "#cccccc",
            "#c4c4c4",
            "#cccccc",
            "#ededed",
            "#d4d4d4",
            "#e0e0e0",
            "#ffffff"),
        fonts: model.fonts("serif", "serif", "mono"),
        radius: 0,
        contentWidth: 700,
        minContrast: model.AAA,
        overrides: {}
    };
}
