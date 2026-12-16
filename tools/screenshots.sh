#!/bin/sh
# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
#
# Take the app screenshots the themes site shows, into
# site/screenshots/<app>/<theme>-<mode>.png, from pinned app releases.
#
#   tools/screenshots.sh                    # every app, every theme it offers
#   tools/screenshots.sh grimoire           # one app
#   tools/screenshots.sh cantrip nordic ivy # some themes of one app
#
# Each release is taken from the workspace checkout (../../apps/<app>) with
# `git archive`, or cloned from the forge when there is none, so a screenshot
# always shows a tagged release, never a working tree. The pins and the date
# go into site/screenshots/VERSIONS, which the commit carries with the images.
#
#   grimoire: its own manual, commands.html (prose, code, a table, both
#             navigation columns), built once; the theme is swapped by
#             rewriting assets/grimoire.css with the release's
#             scripts/theme-css.j, and the mode pinned through its storage key.
#   cantrip:  its examples/sample.md, opened on slide START_SLIDE.
#
# Requires: chromium (or CHROMIUM=...), ImageMagick, git, a Jennifer interpreter.

set -eu

GRIMOIRE_REF=${GRIMOIRE_REF:-0.9.0}
CANTRIP_REF=${CANTRIP_REF:-0.12.0}
START_SLIDE=${START_SLIDE:-6}
CHROMIUM=${CHROMIUM:-chromium}
MAGICK=${MAGICK:-magick}
JENNIFER=${JENNIFER:-jennifer}
FORGE=https://git.jennifer-lang.dev/jennifer-language
# Every image is scaled to this width: legible on a theme page, small in git.
WIDTH=${WIDTH:-960}

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
for tool in "$CHROMIUM" "$MAGICK" "$JENNIFER" git; do
    command -v "$tool" >/dev/null 2>&1 || {
        echo "screenshots: need $tool on PATH" >&2
        exit 1
    }
done

apps=grimoire
apps="$apps cantrip"
if [ $# -gt 0 ]; then
    apps=$1
    shift
fi
only=$*

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# fetch APP REF: the tagged tree of APP in $work/APP.
fetch() {
    mkdir -p "$work/$1"
    if [ -d "../../apps/$1/.git" ] && git -C "../../apps/$1" rev-parse -q --verify "refs/tags/$2" >/dev/null; then
        git -C "../../apps/$1" archive "$2" | tar -x -C "$work/$1"
    else
        git clone --quiet --depth 1 --branch "$2" "$FORGE/$1.git" "$work/$1-clone"
        git -C "$work/$1-clone" archive "$2" | tar -x -C "$work/$1"
    fi
}

# shoot URL OUT W H: one headless capture, scaled to WIDTH.
shoot() {
    # A private profile: without one a headless Chromium hands off to a running
    # browser and hangs, and would write into its profile besides.
    "$CHROMIUM" --headless --disable-gpu --no-sandbox --hide-scrollbars \
        --user-data-dir="$work/chrome" --no-first-run --disable-extensions \
        --window-size="$3,$4" --virtual-time-budget=5000 \
        --screenshot="$work/shot.png" "$1" >/dev/null 2>&1
    mkdir -p "$(dirname "$2")"
    "$MAGICK" "$work/shot.png" -resize "${WIDTH}x" -strip "PNG24:$2"
}

# wanted NAME: whether a theme is among the ones asked for.
wanted() {
    [ -z "$only" ] && return 0
    for t in $only; do
        [ "$t" = "$1" ] && return 0
    done
    return 1
}

grimoire() {
    fetch grimoire "$GRIMOIRE_REF"
    g="$work/grimoire"
    # From its first release on this deck its themes are vendored, as its lock pins.
    if [ -f "$g/scripts/vendor.sh" ]; then
        (cd "$g" && sh scripts/vendor.sh >/dev/null)
    fi
    (cd "$g" && "$JENNIFER" run bin/grimoire build --src docs --out "$work/gsite" --quiet)
    for mode in light dark; do
        sed "s|<head>|<head><script>try{localStorage.setItem(\"grimoire-mode\",\"$mode\");}catch(e){}</script>|" \
            "$work/gsite/commands.html" > "$work/gsite/shot-$mode.html"
    done
    for theme in $(cd "$g" && "$JENNIFER" run bin/grimoire themes | sed -n 's/^  \([a-z][a-z0-9]*\) - .*/\1/p'); do
        wanted "$theme" || continue
        (cd "$g" && "$JENNIFER" run scripts/theme-css.j "$theme" "$work/gsite/assets/grimoire.css")
        for mode in light dark; do
            shoot "file://$work/gsite/shot-$mode.html" "site/screenshots/grimoire/$theme-$mode.png" 1440 900
        done
        echo "  grimoire $theme"
    done
}

cantrip() {
    fetch cantrip "$CANTRIP_REF"
    c="$work/cantrip"
    # From 0.12.0 its themes come from this deck: vendor them as its lock pins.
    if [ -f "$c/scripts/vendor.sh" ]; then
        (cd "$c" && sh scripts/vendor.sh >/dev/null)
    fi
    for theme in $(cd "$c" && "$JENNIFER" run bin/cantrip themes | sed -n '/^themes/,/^ratios/s/^  \([a-z][a-z0-9]*\) .*/\1/p'); do
        wanted "$theme" || continue
        for mode in light dark; do
            (cd "$c" && "$JENNIFER" run bin/cantrip html examples/sample.md --quiet --theme "$theme" \
                --mode "$mode" --start-slide "$START_SLIDE" -o "$work/talk.html")
            shoot "file://$work/talk.html" "site/screenshots/cantrip/$theme-$mode.png" 1280 720
        done
        echo "  cantrip $theme"
    done
}

for app in $apps; do
    case "$app" in
        grimoire) grimoire ;;
        cantrip) cantrip ;;
        *) echo "screenshots: unknown app $app (grimoire, cantrip)" >&2; exit 2 ;;
    esac
done

{
    echo "# The app releases the screenshots were taken with (tools/screenshots.sh)."
    echo "grimoire $GRIMOIRE_REF"
    echo "cantrip $CANTRIP_REF"
    echo "taken $(date -u +%Y-%m-%d)"
} > site/screenshots/VERSIONS
echo "done: $(find site/screenshots -name '*.png' | wc -l) images"
