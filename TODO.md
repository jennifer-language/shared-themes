# TODO

Open work and decisions. Design: `docs/design.md`.

## After grimoire 0.9.0 (tagged 2026-12-16)

- `jennifer/`: grimoire pins at 0.9.0, `release.yml` vendor step, house theme
  `extends = "jennifer"` (all pending in its `commit.txt`). Push only after
  grimoire 0.9.0's release and image exist; 0.8.0 refuses `extends`.

## Deck 0.2.1

In it:

- `jennifer` dark `border`: `#2b332e` -> `rgba(238, 242, 232, 0.10)`.
- AA for every pair, `KNOWN_SHORTFALLS` removed:
  - `grimoire`, `nordic`, `solar` `muted`;
  - `nordic`, `carbon` `accent` / `accentHover`;
  - `solar` `accent` / `heading` `#936900`, `onAccent` `#fdf6e3`.

Before cantrip locks it:

- cantrip quote-rule test (pending in its `commit.txt`).
- `theme_test.j`: nordic light accent `#5e81ac` -> `#5476a1`.

After the release:

- Relock grimoire and cantrip.
- Drop `[dark] border` from the manual's `jennifer.toml`.
- Retake screenshots: `jennifer`, `grimoire`, `nordic`, `carbon`, `solar`.

## To decide

- `slides` sans stack: cantrip's `Inter, ...` vs grimoire's `system-ui`.
  Compare `data-fit` shrinks across cantrip's examples on Linux.
- lore DOCX / ODT fonts: `print` uses PDF standard-14 names.
- Lint (`jennifer/`): L106 flags a namespace used only in type annotations;
  `catalog.all()` has no return type (L118).
