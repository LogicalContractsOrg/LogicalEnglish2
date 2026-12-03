#!/bin/bash
# Make the two fly.io servers bigger for an event (a tutorial, a class), and
# put them back afterwards.
#
#   ./eventScale.sh up       bigger machines, and they do not stop when idle
#   ./eventScale.sh down     the sizes in fly.toml, and they stop when idle
#   ./eventScale.sh status   what each app runs now
#   DRY_RUN=1 ./eventScale.sh up    print the commands, change nothing
#
# Each app runs on ONE machine (see /lps2/docs/dev/deploy.md, "One machine,
# and one only"): sessions live in the memory of one process, so a second
# machine loses half of them. So this script makes the machine bigger
# (scale up) and never adds a machine (scale out).
#
# "up" also turns off auto-stop. With auto-stop on, a machine with no
# requests for a few minutes stops, and every session in its memory is lost.
# During a class that pauses to talk, that would hit the students.
#
# Changing the size restarts the machine: run "up" well before the event,
# not during it. A later `fly deploy` puts back the fly.toml settings
# (the "down" sizes); after a deploy during the event, run "up" again.
set -euo pipefail

FLY="${FLY:-fly}"

# app | size for "up" | memory MB for "up" | size for "down" | memory MB for "down"
# The "down" values are those of fly.toml in each repository.
APPS=(
    "logicalenglish2|performance-2x|4096|shared-cpu-1x|2048"
    "lps2|performance-1x|2048|shared-cpu-1x|1024"
)

run() {
    echo "+ $*"
    if [ -z "${DRY_RUN:-}" ]; then "$@"; fi
}

machines_of() {
    "$FLY" machines list -a "$1" -q 2>/dev/null | grep -E '^[0-9a-f]{10,}$' || true
}

change() {
    local app="$1" size="$2" mem="$3" autostop="$4"
    local ids n
    ids=$(machines_of "$app")
    n=$(echo "$ids" | grep -c . || true)
    if [ "$n" -eq 0 ]; then
        echo "$app: no machine found (is flyctl signed in? try: $FLY auth login)" >&2
        return 1
    fi
    if [ "$n" -gt 1 ]; then
        echo "WARNING: $app has $n machines; it should have one (fly scale count 1 -a $app)." >&2
    fi
    for id in $ids; do
        run "$FLY" machine update "$id" -a "$app" --yes \
            --vm-size "$size" --vm-memory "$mem" \
            --autostop="$autostop" --autostart=true
    done
}

case "${1:-}" in
    up)
        for row in "${APPS[@]}"; do
            IFS='|' read -r app upsize upmem _ _ <<< "$row"
            echo "== $app -> $upsize, ${upmem} MB, auto-stop off"
            change "$app" "$upsize" "$upmem" off
        done
        ;;
    down)
        for row in "${APPS[@]}"; do
            IFS='|' read -r app _ _ downsize downmem <<< "$row"
            echo "== $app -> $downsize, ${downmem} MB, auto-stop on"
            change "$app" "$downsize" "$downmem" stop
        done
        ;;
    status)
        for row in "${APPS[@]}"; do
            IFS='|' read -r app _ _ _ _ <<< "$row"
            echo "== $app"
            "$FLY" machines list -a "$app"
        done
        ;;
    *)
        echo "usage: $0 up | down | status   (DRY_RUN=1 to print the commands only)" >&2
        exit 2
        ;;
esac
