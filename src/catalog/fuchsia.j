# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `fuchsia` theme: a clean white page with a magenta accent and
 * faintly rose surfaces, in the family of `carbon` and `nordic`; by night a
 * plum-tinted near-black. Sans throughout.
 * @module fuchsia
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;
import "../syntax.j" as syntax;

/**
 * The theme definition.
 * @return {model.Theme} the `fuchsia` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "fuchsia",
        label: "Fuchsia",
        description: "Clean white with a magenta accent; lively, sans throughout.",
        light: model.palette(
            "#fdfbfd",
            "#f6eff6",
            "#efe3ef",
            "#e3d1e3",
            "#382a38",
            "#69566a",
            "#251725",
            "#a21caf",
            "#82168c",
            "#ffffff",
            "#382a38",
            "#f4edf4",
            "rgba(162, 28, 175, 0.14)",
            "rgba(37, 23, 37, 0.12)"),
        dark: model.palette(
            "#1a121a",
            "#221822",
            "#2b1e2b",
            "#412d41",
            "#eadcea",
            "#b19bb1",
            "#f8eef8",
            "#e879f9",
            "#f0a0fb",
            "#1a121a",
            "#eadcea",
            "#201720",
            "rgba(232, 121, 249, 0.2)",
            "rgba(0, 0, 0, 0.5)"),
        syntaxLight: syntax.light(),
        syntaxDark: syntax.dark(),
        fonts: model.fonts("sans", "sans", "mono"),
        radius: 6,
        contentWidth: 780,
        minContrast: model.AA,
        overrides: {}
    };
}
