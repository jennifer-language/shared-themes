# Design

Why `@jennifer/themes` is shaped as it is. What is still to do or to decide is
`../TODO.md`.

## One theme, every app

grimoire had eleven themes; cantrip re-typed ten of them by hand in its own
model and added three. The copies had already drifted (cantrip lacked
`sixtyfour`), and lore would have made a third. A theme now exists once:
`theme = "nordic"` means the same colours, type and corners in a book, a talk
and a wiki, and a house theme file written once works in all of them.

## A deck that is not published

jvc resolves nothing but a scoped deck, so the repository carries a manifest
named `@jennifer/themes`, and apps take it through `[sources]`. It is not a
deck for general use and is never published: there is no `[package.urls]
deck`, and the `@jennifer` scope is held by the registry's operator, so no one
else can publish under the name an app might fall back to.

## The model is grimoire's

grimoire's 14-token palette is the richer one, and cantrip's eight colours map
onto it exactly (`background` is `bg`, `quoteBar` is `border`, ...). cantrip's
print colours were the light palette's code shade and accent, except for its
own three themes' quote rule and `plain`'s dark-mode print shade; the `print`
layer now derives them all the same way.

## Layers, not per-app themes

A web page, a slide on a fixed stage and a sheet of paper need different
fonts and paper has no dark mode, but they should not look different. So a
theme names a font **role** per slot, each layer maps roles to its own fonts
(system stacks on the web, Helvetica-width stacks on slides so a slide fits
the same everywhere, the PDF standard-14 fonts in print), and `print` takes
the light scheme. A layer may change only what its medium forces; the tests
check that the accent and the font roles stay the theme's.

A DOCX or ODT is drawn with `print` too, but Word and LibreOffice do not know
the standard-14 names, so `officeFont` maps them to `Arial`, `Times New Roman`
and `Courier New`: the same widths, so a document lays out like its PDF. It is
a function, not a fourth layer, because nothing else differs.

## Contrast is measured, not assumed

Every text pair is held to WCAG AA (AAA for `contrast`) in every layer. The
default code colours fall under AA on most light grounds, so they are made
legible on their code background, as cantrip has always done. The nine
shipped values that fell short when the deck was built were darkened in
0.2.1, each in OKLab with its hue and chroma kept and only just past AA
(`solar`'s gold moved most); there are no exceptions.

## Theme files take over what was CSS

The Jennifer docs theme needed CSS for its self-hosted fonts and its code
colours. Both are now theme-file tables (`[[font]]`, `[syntax.*]`), which also
reach slides and paper. What remains CSS (`stylesheet`, per layer if needed)
is written against one app's layout, so the loader returns its path and the
app decides what to do with it.

## CSS at two levels

grimoire and cantrip select a mode differently (`data-theme`, or
`data-mode="auto"`) and arrange their blocks differently, and grimoire's
`--gr-*` names are documented override points. So the deck offers rows and a
`block` helper for an app that keeps its own layout, and a complete
`stylesheet` with a prefix and a mode attribute for one that does not.

## One site for the themes

The themes site is generated from the catalogue by a Jennifer script, not
built with grimoire, so it needs none of the apps and cannot fall behind a
theme. It wears its own themes, shows each one like the press kit shows the
brand colours, and carries screenshots from pinned app releases. Every app's
docs link to it instead of keeping a gallery of their own.
