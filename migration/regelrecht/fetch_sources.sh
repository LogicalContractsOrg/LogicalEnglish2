#!/bin/sh
# RegelRecht (NederlandseDigitaleDienst/regelrecht, EUPL-1.2) at the commit
# corpus.pl pins, into .cache/regelrecht (gitignored).
set -e
cd "$(dirname "$0")"
COMMIT=$(sed -n "s/^corpus_commit('\([0-9a-f]*\)').*/\1/p" corpus.pl)
mkdir -p .cache
if [ "$(cat .cache/regelrecht.commit 2>/dev/null)" != "$COMMIT" ]; then
    rm -rf .cache/regelrecht .cache/regelrecht-*
    curl -sSL "https://codeload.github.com/NederlandseDigitaleDienst/regelrecht/tar.gz/$COMMIT" | tar xz -C .cache
    mv ".cache/regelrecht-$COMMIT" .cache/regelrecht
    echo "$COMMIT" > .cache/regelrecht.commit
fi
echo "regelrecht at $COMMIT in .cache/regelrecht"
