#!/bin/sh
# SPDX-License-Identifier: LGPL-3.0-only
# SPDX-FileCopyrightText: Copyright (C) 2026 mplx <mplx@jennifer-lang.dev>
#
# The whole gate, in the order a failure is cheapest to read: formatting,
# lint, docblocks, every test overlay, the agreement with grimoire's and
# cantrip's themes (only where their sibling checkouts exist), and a build
# of the site. This is what CI runs.
#
# Set JENNIFER=/path/to/jennifer to test against a specific interpreter.

set -eu

JENNIFER="${JENNIFER:-jennifer}"
cd "$(dirname "$0")/.."

SOURCES="src/*.j src/catalog/*.j tools/*.j"
status=0

step() {
    printf '\n==> %s\n' "$1"
}

step "jennifer version"
"$JENNIFER" version

step "fmt --check"
# shellcheck disable=SC2086
if unformatted="$("$JENNIFER" fmt -l $SOURCES)" && [ -z "$unformatted" ]; then
    echo "all files formatted"
else
    echo "$unformatted" | sed 's/^/  needs fmt: /'
    echo "run: $JENNIFER fmt -w $SOURCES"
    status=1
fi

step "no em-dashes"
if grep -rlP '\x{2014}' --exclude=JENNIFER.md --exclude-dir=.git --exclude-dir=build --exclude-dir=vendor . ; then
    echo "  the files above contain an em-dash"
    status=1
else
    echo "none"
fi

step "lint"
# shellcheck disable=SC2086
"$JENNIFER" lint $SOURCES || status=1

step "docblocks"
"$JENNIFER" run tools/docblock-check.j src || status=1

step "tests"
for t in src/*_test.j; do
    if out="$("$JENNIFER" test "$t" 2>&1)"; then
        echo "ok   $t: $(echo "$out" | tail -1)"
    else
        echo "FAIL $t"
        echo "$out" | grep -v '^PASS' | sed 's/^/  /'
        status=1
    fi
done

step "agreement with grimoire and cantrip"
if [ -f ../../apps/grimoire/src/theme.j ] && [ -f ../../apps/cantrip/src/theme.j ]; then
    "$JENNIFER" run tools/agree.j || status=1
else
    echo "skipped: ../../apps/grimoire and ../../apps/cantrip are not checked out in this workspace"
fi

if [ -f tools/site.j ]; then
    step "site"
    "$JENNIFER" run tools/site.j build/site || status=1
fi

if [ "$status" -ne 0 ]; then
    printf '\nFAILED\n'
fi
exit "$status"
