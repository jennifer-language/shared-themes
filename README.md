# shared-themes

The colour themes of Jennifer's own apps, written once. `theme = "nordic"`
means the same colours, type and corners in a [grimoire](https://grimoire.jennifer-lang.dev/)
book, a [cantrip](https://cantrip.jennifer-lang.dev/) talk and a lore wiki, and
a house theme file written once works in all three.

Every theme is shown at **<https://jennifer-language.github.io/shared-themes/>**:
colours, code colours, fonts, contrast and screenshots from the apps.

## What it is

A deck named `@jennifer/themes` that Jennifer's apps vendor with `jvc`. It is
**not published** to the registry: an app takes it straight from this
repository.

```toml
[decks]
"@jennifer/themes" = "^0.1.0"

[sources]
"@jennifer/themes" = "https://git.jennifer-lang.dev/jennifer-language/shared-themes.git"
```

```jennifer
import "@jennifer/themes/" as themes;
import "@jennifer/themes/model.j" as model;          # to name a type
import "@jennifer/themes/css.j" as css;
import "@jennifer/themes/themefile.j" as themefile;

def loaded as themefile.Loaded init themes.resolve("nordic", "grimoire");
def web as model.Resolved init themes.forLayer($loaded.theme, "web");
def sheet as string init css.stylesheet(
    $web,
    css.CssOptions{prefix: "gr", attribute: "data-theme", autoValue: ""});
```

It needs Jennifer 0.30.0 or newer and no capability, so it loads on
`jennifer-tiny`.

## The model

- **14 themes**, each a light and a dark palette of 14 colours, code colours
  for both, three font slots, a corner radius and a text measure.
- **Three layers:** `web` (a reflowing page), `slides` (a fixed stage),
  `print` (a PDF, DOCX or ODT). A theme names a font role per slot (`sans`,
  `serif`, `mono`), and each layer draws the role with its own fonts; `print`
  takes the light scheme for both modes. A layer changes only what its medium
  forces, never the look.
- **Contrast:** text keeps WCAG AA (AAA for `contrast`), and code colours are
  adjusted to reach it on their background.
- **Theme files:** a house theme is a TOML file that `extends` a shipped
  theme; see [the format](https://jennifer-language.github.io/shared-themes/format.html).

| Module | What it holds |
|---|---|
| `themes.j` | the entry: `all`, `names`, `has`, `byName`, `resolve`, `forLayer`, `pageUrl`, `catalogLines`, `SITE` |
| `model.j` | `Palette`, `Syntax`, `Fonts`, `Theme`, `Resolved`, `FontFace`, the slot and token lists |
| `layer.j` | the layers: font roles, print rules, overrides, legible code colours |
| `css.j` | custom-property rows, `block`, `stylesheet`, `fontFaces` |
| `colour.j` | colour notations, hex and channels, WCAG contrast, `tint`, `mix`, `legible` |
| `themefile.j` | the theme-file loader, and `houseFile` to start one from a theme |
| `catalog.j`, `catalog/*.j` | the shipped themes, one file each |
| `syntax.j`, `admonition.j` | the default code colours, the admonition colours |

## Working on it

```sh
tools/check.sh                    # the gate: fmt, lint, docblocks, tests, agreement, site
jennifer test src/layer_test.j    # one suite
jennifer run tools/site.j build/site
tools/screenshots.sh              # retake the app screenshots (chromium, ImageMagick)
```

`tools/agree.j` (part of the gate when `../../apps/grimoire` and
`../../apps/cantrip` are checked out in the workspace) holds the deck to the themes those
apps carry until each takes its themes from here.

To try an untagged change in an app, point `JENNIFER_VENDOR` at a directory
whose `jennifer/themes` is a link to this checkout's `src/` (the layout `jvc`
vendors into: the scope without its `@`, then the deck).

## Licence

LGPL-3.0-only, like grimoire, cantrip and lore. The Jennifer docs theme in
`tests/fixtures/jennifer/` is a copy of `jennifer/site/grimoire-theme/` (MIT).
