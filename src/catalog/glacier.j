# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `glacier` theme: a clean white page with a clear cyan accent and
 * cool, faintly cyan surfaces, in the family of `carbon` and `nordic`; by
 * night a cyan-tinted near-black. Sans throughout.
 * @module glacier
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;
import "../syntax.j" as syntax;

/**
 * The theme definition.
 * @return {model.Theme} the `glacier` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "glacier",
        label: "Glacier",
        description: "Clean white with a clear cyan accent; crisp and cool, sans throughout.",
        light: model.palette(
            "#fbfdfe",
            "#eef6f9",
            "#e1eef3",
            "#cfe1e8",
            "#26363d",
            "#556870",
            "#14262d",
            "#0e7490",
            "#0b5c72",
            "#ffffff",
            "#26363d",
            "#ecf4f7",
            "rgba(14, 116, 144, 0.16)",
            "rgba(20, 38, 45, 0.12)"),
        dark: model.palette(
            "#0f181c",
            "#152126",
            "#1b2a30",
            "#2b3d45",
            "#d6e4ea",
            "#93a9b2",
            "#eef6f9",
            "#5cc8e0",
            "#84d8ea",
            "#0f181c",
            "#d6e4ea",
            "#132026",
            "rgba(92, 200, 224, 0.2)",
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
