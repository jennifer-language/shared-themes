# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The default code colours: Atom One Light on a light scheme, Atom One Dark
 * on a dark one. Grimoire and cantrip have both drawn code with this pair, and
 * one pair tuned to sit on warm and cool grounds alike reads better across the
 * themes than a hand-tuned set per theme would. A theme with a reason to
 * differ (`solar`, `contrast`) carries its own.
 * @module syntax
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "./model.j" as model;

/**
 * The default code colours on a light scheme (Atom One Light).
 * @return {model.Syntax} the colours
 */
export func light() as model.Syntax {
    return model.syntax(
        "#9aa0a6",
        "#a626a4",
        "#0184bc",
        "#986801",
        "#50a14f",
        "#986801",
        "#e45649",
        "#b26a00",
        "#c18401",
        "#4078f2");
}

/**
 * The default code colours on a dark scheme (Atom One Dark).
 * @return {model.Syntax} the colours
 */
export func dark() as model.Syntax {
    return model.syntax(
        "#7f848e",
        "#c678dd",
        "#56b6c2",
        "#d19a66",
        "#98c379",
        "#d19a66",
        "#e06c75",
        "#e5c07b",
        "#e5c07b",
        "#61afef");
}
