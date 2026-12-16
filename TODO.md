# TODO

What is still to do or to decide. The design is in `docs/design.md`; the
state of the code is the code.

## cantrip (migrated 2026-12-16, not yet released)

- **academy:** its CI builds talks with cantrip 0.10.0 (`CANTRIP_REF`). When
  that moves to a release on the deck, add `scripts/vendor.sh` before the
  build.
- **The site:** after that cantrip release, update `CANTRIP_THEMES` in
  `tools/site.j` to every shipped theme, and retake the screenshots
  (`tools/screenshots.sh`, with `CANTRIP_REF` set to the release).

## grimoire (not migrated)

1. Split `src/palette.j` (the model versus `LAYOUT_CSS` and the widths), with
   no change in output.
2. Take the themes from the deck: `[decks]` + `[sources]`, `camcorder.lock`,
   a vendor step in every channel (the release tarball carries `vendor/`;
   Debian, Arch and Docker build from it). The CSS prefix stays `gr`, the
   mode attribute `data-theme`.
3. Accept only when the CSS of every theme (`scripts/theme-css.j`) and the
   PDF are byte-identical, except for: the new themes, and the code colours
   the legibility rule adjusts (grimoire draws them unadjusted today, under
   AA on every light theme).
4. Then `tools/agree.j` goes, with its step in `tools/check.sh`.
5. **The manual's house theme extends `jennifer`:**
   `jennifer/site/grimoire-theme/jennifer.toml` changes `extends = "carbon"`
   to `"jennifer"` and drops `[light]` / `[dark]`, which the theme carries;
   `jennifer.css` drops its code colours (`--gr-syn-*`). What stays: the two
   self-hosted faces, moved to `[[font]]`, the `[fonts]` stacks, and
   `.gr-content h1, h2` as `[web] stylesheet`. Not before the docs workflow's
   grimoire pin (0.8.0) moves to a release on the deck: 0.8.0 refuses
   `extends` naming a theme it does not ship. Compare the manual before and
   after.

## To decide

- **Nine palette values under AA**, in `carbon`, `grimoire`, `nordic` and
  `solar` (`KNOWN_SHORTFALLS` in `src/catalog_test.j`, "Below WCAG 2.2 AA" on
  the site): fix each value (an app's output changes) or keep it with a
  reason.
- **The `slides` sans stack** is cantrip's (`Inter, Helvetica Neue, ...`).
  grimoire's `system-ui` stack would differ per system on a fixed stage;
  decide after checking how many slides of cantrip's examples shrink to fit
  (`data-fit`) on Linux with each.
- **Fonts for lore's DOCX / ODT:** the `print` layer's fonts are PDF
  standard-14 names (`Helvetica`, `Times-Roman`, `Courier`); what a DOCX or
  ODT should name instead.
- **Lint (in `jennifer/`):** L106 counts a namespace used only in a type
  annotation as unused, so `catalog.all()` declares no return type (L118,
  info).
