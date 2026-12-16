# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `jennifer` theme: the Jennifer brand, as the website and the press kit
 * show it. Ink and paper with an ember accent, dark-first: the dark scheme is
 * the website's default, the light one its light theme. The colours and the
 * code colours are those of the official manual's house theme
 * (`jennifer/site/grimoire-theme/`); its typefaces, Archivo and Spline Sans
 * Mono, are self-hosted there and stay in a house theme that extends this one,
 * so a shipped theme fetches no font.
 * @module jennifer
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;

/**
 * The theme definition.
 * @return {model.Theme} the `jennifer` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "jennifer",
        label: "Jennifer",
        description: "Ink and ember, dark-first: the Jennifer brand of the website and the " +
            "press kit.",
        light: model.palette(
            "#f6f7f8",
            "#eef0f2",
            "#e7eaee",
            "#d5dae0",
            "#2c333b",
            "#54606c",
            "#10151a",
            "#c2410c",
            "#9a3412",
            "#ffffff",
            "#10151a",
            "#e1e8f0",
            "rgba(244, 119, 47, 0.14)",
            "rgba(16, 21, 26, 0.18)"),
        dark: model.palette(
            "#0c100e",
            "#131a16",
            "#18201b",
            "rgba(238, 242, 232, 0.10)",
            "#d7dbd1",
            "#9aa79b",
            "#f1efe7",
            "#f4772f",
            "#ff9351",
            "#0c100e",
            "#f1efe7",
            "#1f2822",
            "rgba(244, 119, 47, 0.20)",
            "rgba(0, 0, 0, 0.28)"),
        syntaxLight: model.syntax(
            "#6b7683",
            "#c2410c",
            "#8a6410",
            "#9a7018",
            "#15803d",
            "#9a7018",
            "#10151a",
            "#8a6410",
            "#0f766e",
            "#9a3412"),
        syntaxDark: model.syntax(
            "#6e7d74",
            "#ff8a4c",
            "#e9c06a",
            "#e6d17a",
            "#7fd096",
            "#e6d17a",
            "#f1efe7",
            "#e9c06a",
            "#4fc2a4",
            "#ffc09b"),
        fonts: model.fonts("sans", "sans", "mono"),
        radius: 4,
        contentWidth: 800,
        minContrast: model.AA,
        overrides: {}
    };
}
