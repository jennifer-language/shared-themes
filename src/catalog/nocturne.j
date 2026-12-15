# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The `nocturne` theme, after Dracula (MIT, draculatheme.com): neon on night,
 * dark-first, with purple headings, pink links and Dracula's vivid code
 * colours; by day Dracula's own light variant, Alucard, on warm paper. Where
 * a Dracula colour falls under AA on its ground (its comment blue-grey as
 * secondary text), a lighter shade of the same hue is used; the code colours
 * keep Dracula's and are adjusted like every theme's.
 * @module nocturne
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "../model.j" as model;

/**
 * The theme definition.
 * @return {model.Theme} the `nocturne` theme
 */
export func theme() as model.Theme {
    return model.Theme{
        name: "nocturne",
        label: "Nocturne",
        description: "Neon on night after Dracula: purple headings, pink links; Alucard by day.",
        light: model.palette(
            "#fffbeb",
            "#f4efdc",
            "#ebe5ce",
            "#cfcfde",
            "#1f1f1f",
            "#6c664b",
            "#644ac9",
            "#a3144d",
            "#7f0f3c",
            "#fffbeb",
            "#1f1f1f",
            "#f4efdc",
            "rgba(100, 74, 201, 0.16)",
            "rgba(31, 31, 31, 0.14)"),
        dark: model.palette(
            "#282a36",
            "#21222c",
            "#343746",
            "#44475a",
            "#f8f8f2",
            "#b1b5cc",
            "#bd93f9",
            "#ff79c6",
            "#ff92d0",
            "#282a36",
            "#f8f8f2",
            "#21222c",
            "rgba(189, 147, 249, 0.25)",
            "rgba(0, 0, 0, 0.5)"),
        syntaxLight: model.syntax(
            "#6c664b",
            "#a3144d",
            "#036a96",
            "#644ac9",
            "#846e15",
            "#644ac9",
            "#1f1f1f",
            "#cb3a2a",
            "#a34d14",
            "#14710a"),
        syntaxDark: model.syntax(
            "#6272a4",
            "#ff79c6",
            "#8be9fd",
            "#bd93f9",
            "#f1fa8c",
            "#bd93f9",
            "#f8f8f2",
            "#ff5555",
            "#ffb86c",
            "#50fa7b"),
        fonts: model.fonts("sans", "sans", "mono"),
        radius: 8,
        contentWidth: 760,
        minContrast: model.AA,
        overrides: {}
    };
}
