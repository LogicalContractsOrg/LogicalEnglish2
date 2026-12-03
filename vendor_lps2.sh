#!/bin/bash
# vendor_lps2.sh — copy the part of LPS2 that a translator here loads into
# vendor/lps2/, for the Docker image.
#
#   ./vendor_lps2.sh [/path/to/lps2]      (default: $LPS2_DIR, then ../lps2)
#
# The Drools door of this server (File ▸ Open of a .drl file, which writes
# Logical English for LPS: migration/drools/drl_twin.pl) reads the DRL with
# LPS2's own front end, src/syntax/lps_drools.pl, and that module is written
# against LPS2's core (src/core). The image has no LPS2 checkout, so without
# this copy the door answers "Unknown procedure: drl_twin:drl_parse/3".
#
# What it copies: src/core/ and src/syntax/ (about 700 KB, Apache-2.0 like
# this repository) and the `lps` launcher, which is how
# migration/le2_paths.pl recognises an LPS2 checkout. The Dockerfile points
# LPS2_DIR at the copy. vendor/lps2/ is gitignored: it is a copy, made
# afresh for each image.
set -e

cd "$(dirname "$0")"
LPS2="${1:-${LPS2_DIR:-../lps2}}"
OUT="vendor/lps2"

rm -rf "$OUT"
if [ ! -f "$LPS2/src/syntax/lps_drools.pl" ] || [ ! -f "$LPS2/lps" ]; then
    echo "no LPS2 at $LPS2 (looking for src/syntax/lps_drools.pl): the image will have no Drools door." >&2
    exit 0
fi
echo "vendoring LPS2's core and syntax (for the Drools door) from $LPS2"
mkdir -p "$OUT/src"
cp -R "$LPS2/src/core" "$LPS2/src/syntax" "$OUT/src/"
cp "$LPS2/lps" "$OUT/lps"
find "$OUT" -name node_modules -prune -exec rm -rf {} +
