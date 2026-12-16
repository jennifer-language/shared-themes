# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `brass` theme: a clean, barely warm white page with an amber-gold
 * accent, in the family of `carbon` and `nordic`; by night a warm
 * near-black with a brighter gold. The light accent is the deep end of
 * amber, as gold itself does not reach AA on white. Sans throughout.
 * @module brass
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;
import "../syntax.j" as syntax;

/**
 * The theme definition.
 * @return {model.Theme} the `brass` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "brass",
        label: "Brass",
        description: "Clean warm white with an amber-gold accent; warm, sans throughout.",
        light: model.palette(
            "#fdfcfa",
            "#f7f3ec",
            "#efe8dc",
            "#e2d8c6",
            "#3a342a",
            "#6b6152",
            "#241f17",
            "#8a5a00",
            "#6e4800",
            "#ffffff",
            "#3a342a",
            "#f5f1e9",
            "rgba(180, 120, 0, 0.16)",
            "rgba(36, 31, 23, 0.12)"),
        dark: model.palette(
            "#17140f",
            "#1f1b14",
            "#28231a",
            "#3e3628",
            "#ebe3d3",
            "#b3a690",
            "#f9f3e8",
            "#f2b544",
            "#f6c76f",
            "#17140f",
            "#ebe3d3",
            "#1d1912",
            "rgba(242, 181, 68, 0.2)",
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
