# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
# pragma-jennifer-version: >=0.30.0

/**
 * The shipped themes. Adding one means writing `src/catalog/<name>.j` and
 * listing it in `all()` here.
 * @module catalog
 * @author mplx <mplx@jennifer-lang.dev>
 * @license LGPL-3.0-only
 */
import "./catalog/grimoire.j" as grimoire;
import "./catalog/obsidian.j" as obsidian;
import "./catalog/meridian.j" as meridian;
import "./catalog/nordic.j" as nordic;
import "./catalog/carbon.j" as carbon;
import "./catalog/ivy.j" as ivy;
import "./catalog/sepia.j" as sepia;
import "./catalog/orchid.j" as orchid;
import "./catalog/ember.j" as ember;
import "./catalog/terminal.j" as terminal;
import "./catalog/sixtyfour.j" as sixtyfour;
import "./catalog/plain.j" as plain;
import "./catalog/solar.j" as solar;
import "./catalog/contrast.j" as contrast;
import "./catalog/jennifer.j" as jennifer;
import "./catalog/crimson.j" as crimson;
import "./catalog/newsprint.j" as newsprint;
import "./catalog/spectrum.j" as spectrum;
import "./catalog/pastel.j" as pastel;
import "./catalog/nocturne.j" as nocturne;
import "./catalog/harvest.j" as harvest;
import "./catalog/dusk.j" as dusk;
import "./catalog/sage.j" as sage;
import "./catalog/wave.j" as wave;
import "./catalog/glacier.j" as glacier;
import "./catalog/fern.j" as fern;
import "./catalog/fuchsia.j" as fuchsia;
import "./catalog/brass.j" as brass;

/**
 * Every shipped theme: grimoire's eleven in grimoire's order, then cantrip's
 * three, the ten added in 0.2.0, and the four added in 0.3.0. An app that
 * falls back to "the first theme" should name its default instead of relying
 * on this order.
 * @return {list of model.Theme} the themes
 */
export func all() {
    return [
        grimoire.theme(),
        obsidian.theme(),
        meridian.theme(),
        nordic.theme(),
        carbon.theme(),
        ivy.theme(),
        sepia.theme(),
        orchid.theme(),
        ember.theme(),
        terminal.theme(),
        sixtyfour.theme(),
        plain.theme(),
        solar.theme(),
        contrast.theme(),
        jennifer.theme(),
        crimson.theme(),
        newsprint.theme(),
        spectrum.theme(),
        pastel.theme(),
        nocturne.theme(),
        harvest.theme(),
        dusk.theme(),
        sage.theme(),
        wave.theme(),
        glacier.theme(),
        fern.theme(),
        fuchsia.theme(),
        brass.theme()
    ];
}
