# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The admonition colours: note, tip, important, warning, caution.
 *
 * Not per theme, because these colours mean something: a warning is amber in
 * every theme or it is not a warning, and a reader who has seen one on GitHub
 * recognises it here, which is why the five hues are GitHub's. Each kind has
 * an accent (the rule down the side and the label) and a fill: the same hue at
 * low alpha, so it composes with whatever background a theme puts behind it.
 * @module admonition
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */

/**
 * One kind's colours on one scheme.
 * @field kind {string} the admonition kind, one of `KINDS`
 * @field accent {string} the rule and label colour
 * @field fill {string} the translucent panel fill
 */
export def struct Admonition {
    kind as string,
    accent as string,
    fill as string
};

/** The admonition kinds, in the order they are listed. */
export def const KINDS as list of string init ["note", "tip", "important", "warning", "caution"];

/**
 * The admonition colours on a scheme.
 * @param dark {bool} true for the dark scheme
 * @return {list of Admonition} one entry per kind, in `KINDS` order
 */
export func colours(dark as bool) as list of Admonition {
    if ($dark) {
        return [
            Admonition{kind: "note", accent: "#6cb0f8", fill: "rgba(108, 176, 248, 0.13)"},
            Admonition{kind: "tip", accent: "#55d07f", fill: "rgba(85, 208, 127, 0.13)"},
            Admonition{kind: "important", accent: "#b287f7", fill: "rgba(178, 135, 247, 0.13)"},
            Admonition{kind: "warning", accent: "#e0aa3a", fill: "rgba(224, 170, 58, 0.14)"},
            Admonition{kind: "caution", accent: "#f77f7f", fill: "rgba(247, 127, 127, 0.13)"}
        ];
    }
    return [
        Admonition{kind: "note", accent: "#1f6feb", fill: "rgba(31, 111, 235, 0.08)"},
        Admonition{kind: "tip", accent: "#1a7f37", fill: "rgba(26, 127, 55, 0.08)"},
        Admonition{kind: "important", accent: "#8250df", fill: "rgba(130, 80, 223, 0.08)"},
        Admonition{kind: "warning", accent: "#9a6700", fill: "rgba(154, 103, 0, 0.09)"},
        Admonition{kind: "caution", accent: "#cf222e", fill: "rgba(207, 34, 46, 0.08)"}
    ];
}
