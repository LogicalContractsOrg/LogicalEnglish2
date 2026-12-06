#!/bin/bash
# Make the two fly.io servers bigger for an event (a tutorial, a class), and
# put them back afterwards.
#
#   ./eventScale.sh up       bigger machines, and they do not stop when idle
#   ./eventScale.sh down     the sizes in fly.toml, and they stop when idle
#   ./eventScale.sh status   what each app runs now
#   DRY_RUN=1 ./eventScale.sh up    print the commands, change nothing
#
#   ./eventScale.sh up   event-keys.env        and the language-model keys of an
#                                              event (fly.io secrets of both apps)
#   ./eventScale.sh down normal-keys.env       and the keys of every other day
#
#   ./eventScale.sh up   event-keys.env 30     the same, with a budget of 30 US
#   ./eventScale.sh down normal-keys.env 5     dollars instead of the file's
#
# A keys file (both are kept out of git) has one NAME=VALUE on each line:
#     ANTHROPIC_API_KEY=sk-ant-...
#     LE_SERVER_LLM_MODELS=claude-haiku-5-5
#     LE_SERVER_LLM_BUDGET_USD=50
# The file decides the keys: the language-model secrets that an app has and
# the file does not name (an OpenAI key of an earlier event, say) are
# removed. A file with no NAME=VALUE line leaves the apps with no key at all.
# Without a file, the keys stay as they are. The values are never printed.
#
# LE_SERVER_LLM_MODELS limits the server's keys to the models it lists,
# separated by commas: a model ("claude-haiku-5-5", "openai/gpt-6-luna") or a
# whole provider ("groq"). Without it, the server's keys serve every model of
# their providers. (docs/user/guide/assistants.md, "The limit of the server's
# keys"; llm/llm_client.pl, server_key_allows/1.)
#
# LE_SERVER_LLM_BUDGET_USD (MaxUSDBudget, the third argument, overrides it)
# is the most that EACH app may spend with the server's keys. Each server
# counts the approximate cost of every model call it makes with those keys,
# and refuses further calls with them once the total reaches the budget.
# The script also sets LE_SERVER_LLM_BUDGET_SINCE to the present time: the
# count starts again from zero at each "up" and each "down". Without a
# budget there is no limit of the server's own.
# A visitor who enters their own key in the assistant's settings is not
# counted and not stopped. The visitors never see the amounts; the server's
# log has them:  fly logs -a logicalenglish2 | grep "LLM budget"
# The budget is approximate: calls already running still finish; each
# machine counts for itself; and a machine that restarts (a deploy, a crash,
# auto-stop when idle) starts its count from zero again, unless the count is
# kept on a fly.io volume (LE_SERVER_LLM_BUDGET_FILE). How:
# docs/dev/scaling.md, "The budget of the server's keys".
# (LE2 llm/llm_budget.pl, LPS2 src/edges/lps_llm_budget.pl.)
#
# This script makes each machine bigger (scale up). It does not add
# machines (scale out): for that, and for what changes with several
# machines, see docs/dev/scaling.md here and /lps2/docs/dev/deploy.md, "More
# than one machine". When an app has several machines, the script changes
# every one of them.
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

# The ids of an app's machines (14 hexadecimal digits each). flyctl's output
# differs between versions, so: the ids anywhere in the quiet list, else the
# "id" fields of the JSON list.
machines_of() {
    local ids
    ids=$("$FLY" machines list -a "$1" -q 2>/dev/null \
          | sed 's/\x1b\[[0-9;]*m//g' | tr -d '\r' \
          | grep -oE '(^|[^0-9a-f])[0-9a-f]{14}([^0-9a-f]|$)' | grep -oE '[0-9a-f]{14}' | sort -u || true)
    if [ -z "$ids" ]; then
        ids=$("$FLY" machines list -a "$1" --json 2>/dev/null \
              | grep -oE '"id": *"[0-9a-f]{14}"' | grep -oE '[0-9a-f]{14}' | sort -u || true)
    fi
    echo "$ids"
}

change() {
    local app="$1" size="$2" mem="$3" autostop="$4"
    local ids n
    ids=$(machines_of "$app")
    n=$(echo "$ids" | grep -c . || true)
    if [ "$n" -eq 0 ]; then
        echo "$app: no machine id found in the output of '$FLY machines list -a $app'. It said:" >&2
        "$FLY" machines list -a "$app" >&2 || true
        return 1
    fi
    if [ "$n" -gt 1 ]; then
        echo "$app has $n machines: changing each of them." >&2
    fi
    for id in $ids; do
        run "$FLY" machine update "$id" -a "$app" --yes \
            --vm-size "$size" --vm-memory "$mem" \
            --autostop="$autostop" --autostart=true
    done
}

# The language-model secrets this script manages. Other secrets (the
# sign-in's, LC_AUTH_SECRET, ...) are never touched.
LLM_SECRETS="OPENAI_API_KEY GROQ_API_KEY ANTHROPIC_API_KEY TOGETHER_API_KEY TOGETHERAI_API_KEY GEMINI_API_KEY GOOGLE_API_KEY GOOGLE_GENERATIVE_AI_API_KEY LE_SERVER_LLM_MODELS LE_SERVER_LLM_BUDGET_USD LE_SERVER_LLM_BUDGET_SINCE"

# The NAME=VALUE lines of the keys file, with MaxUSDBudget in place of the
# file's budget, and the start of the count.
secret_lines() {
    grep -E '^[A-Za-z_][A-Za-z0-9_]*=' "$1" \
        | if [ -n "$BUDGET" ]; then grep -v '^LE_SERVER_LLM_BUDGET_USD='; else cat; fi \
        | grep -v '^LE_SERVER_LLM_BUDGET_SINCE=' || true
    if [ -n "$BUDGET" ]; then echo "LE_SERVER_LLM_BUDGET_USD=$BUDGET"; fi
    echo "LE_SERVER_LLM_BUDGET_SINCE=$SINCE"
}

# The budget the apps get: MaxUSDBudget, or the file's.
budget_of() {
    if [ -n "$BUDGET" ]; then echo "$BUDGET"
    else grep -E '^LE_SERVER_LLM_BUDGET_USD=' "$1" | tail -1 | cut -d= -f2 || true
    fi
}

apply_keys() {
    local file="$1" app names stale b
    names=$(secret_lines "$file" | cut -d= -f1 | tr '\n' ' ')
    b=$(budget_of "$file")
    for row in "${APPS[@]}"; do
        IFS='|' read -r app _ _ _ _ <<< "$row"
        echo "== $app: secrets ${names}from $file, budget ${b:-none} (restarts the machines)"
        # What the app has now, of the secrets this script manages, that the
        # file does not name.
        stale=""
        for n in $("$FLY" secrets list -a "$app" 2>/dev/null | awk 'NR>1 {print $1}'); do
            case " $LLM_SECRETS " in *" $n "*) ;; *) continue ;; esac
            case " $names " in *" $n "*) ;; *) stale="$stale $n" ;; esac
        done
        if [ -n "$stale" ]; then
            # shellcheck disable=SC2086
            run "$FLY" secrets unset -a "$app" $stale
        fi
        echo "+ $FLY secrets import -a $app   (the lines above)"
        if [ -z "${DRY_RUN:-}" ]; then
            secret_lines "$file" | "$FLY" secrets import -a "$app"
        fi
    done
}

KEYS_FILE="${2:-}"
BUDGET="${3:-}"
SINCE=$(date -u +%Y-%m-%dT%H:%M:%SZ)
if [ -n "$KEYS_FILE" ] && [ ! -r "$KEYS_FILE" ]; then
    echo "$0: cannot read the keys file $KEYS_FILE" >&2
    exit 2
fi
if [ -n "$BUDGET" ] && [ -z "$KEYS_FILE" ]; then
    echo "$0: MaxUSDBudget comes after a keys file (it overrides the file's LE_SERVER_LLM_BUDGET_USD)" >&2
    exit 2
fi
if [ -n "$BUDGET" ] && ! { [[ "$BUDGET" =~ ^[0-9]+([.][0-9]+)?$ ]] && awk "BEGIN{exit !($BUDGET>0)}"; }; then
    echo "$0: MaxUSDBudget must be a positive number of US dollars, such as 20 or 7.5 (got: $BUDGET)" >&2
    exit 2
fi

FAILED=0
case "${1:-}" in
    up)
        if [ -n "$KEYS_FILE" ]; then apply_keys "$KEYS_FILE"; fi
        for row in "${APPS[@]}"; do
            IFS='|' read -r app upsize upmem _ _ <<< "$row"
            echo "== $app -> $upsize, ${upmem} MB, auto-stop off"
            change "$app" "$upsize" "$upmem" off || FAILED=1
        done
        ;;
    down)
        if [ -n "$KEYS_FILE" ]; then apply_keys "$KEYS_FILE"; fi
        for row in "${APPS[@]}"; do
            IFS='|' read -r app _ _ downsize downmem <<< "$row"
            echo "== $app -> $downsize, ${downmem} MB, auto-stop on"
            change "$app" "$downsize" "$downmem" stop || FAILED=1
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
        echo "usage: $0 up [event-keys-file [MaxUSDBudget]] | down [normal-keys-file [MaxUSDBudget]] | status   (DRY_RUN=1 to print the commands only)" >&2
        exit 2
        ;;
esac
exit "$FAILED"
