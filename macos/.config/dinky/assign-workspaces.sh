#!/bin/bash
# Re-apply the workspace rules in dinky.toml to windows that already exist.
#
# dinky runs a [[rules]] command once, when a window first appears. macOS
# restores app windows at login before dinky has read the windows, so those
# windows never see their rule and keep whatever Space macOS gave them. That
# is how Slack or Mailspring ended up on the wrong workspace after a restart.
#
# [hooks] startup runs this after dinky's first read of the windows and
# displays. Later passes catch the apps that login items start a few seconds
# after dinky. A window already on the workspace its rule names is not touched.
set -u
# bash 3.2, the /bin/bash this runs under at login, matches app-name rules
# case-insensitively only through nocasematch.
shopt -s nocasematch

config="${DINKY_CONFIG:-$HOME/.config/dinky/dinky.toml}"
log="${DINKY_ASSIGN_LOG:-$HOME/Library/Logs/dinky-assign.log}"
[ -r "$config" ] || exit 0

dinky=$(command -v dinky || echo /opt/homebrew/bin/dinky)
[ -x "$dinky" ] || exit 0

# Seconds to wait before each pass. Apps opened by a login item arrive late,
# and macOS session restore can take a minute on a busy login. A test sets
# DINKY_ASSIGN_PASSES=0 to make one pass only.
IFS=' ' read -r -a passes <<< "${DINKY_ASSIGN_PASSES:-0 8 20 40 60}"

log() { printf '%s %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >>"$log"; }

# Rules as selector, value, workspace number, one per line. The selector is the
# TOML key that names the app, so app-id and app-name rules both work.
targets() {
    awk '
        function value(line,   s) {
            sub(/#.*/, "", line)
            s = line
            sub(/^[^=]*=[ \t]*/, "", s)
            sub(/[ \t]+$/, "", s)
            gsub(/^[\047"]|[\047"]$/, "", s)
            return s
        }
        function flush() {
            if (inrules && name_col != "" && workspace != "")
                printf "%s\t%s\t%s\n", name_col, name_value, workspace
            name_col = ""; name_value = ""; workspace = ""
        }
        /^[ \t]*\[\[rules\]\][ \t]*$/ { flush(); inrules = 1; next }
        /^[ \t]*\[/ { flush(); inrules = 0; next }
        inrules {
            line = $0
            if (line ~ /^[ \t]*app-id[ \t]*=/) {
                name_col = "id"; name_value = value(line); next
            }
            if (line ~ /^[ \t]*app-name[ \t]*=/) {
                name_col = "name"; name_value = value(line); next
            }
            if (match(line, /move-window-to-workspace[ \t]+[0-9]+/)) {
                workspace = substr(line, RSTART, RLENGTH)
                gsub(/[^0-9]/, "", workspace)
            }
        }
        END { flush() }
    ' "$config"
}

# Managed windows as id, workspace, bundle ID, app name, title.
windows() {
    "$dinky" list-windows --all \
        --format '%{window-id}%{tab}%{workspace}%{tab}%{app-bundle-id}%{tab}%{app-name}%{tab}%{window-title}%{newline}'
}

rule_matches() {
    local kind=$1 value=$2 appid=$3 app=$4
    case "$kind" in
        id) [ "$appid" = "$value" ] ;;
        name) [[ "$app" =~ $value ]] ;;
        *) return 1 ;;
    esac
}

# Windows whose workspace differs from the last rule that names them.
plan() {
    local -a rules=()
    local list id space appid app title kind value want last entry

    while IFS= read -r entry; do
        rules+=("$entry")
    done < <(targets)
    list=$(windows) || return 0

    while IFS=$'\t' read -r id space appid app title; do
        [ -n "${id:-}" ] || continue
        last=''
        for entry in "${rules[@]}"; do
            IFS=$'\t' read -r kind value want <<<"$entry"
            rule_matches "$kind" "$value" "$appid" "$app" && last=$want
        done
        [ -n "$last" ] && [ "$space" != "$last" ] || continue
        printf '%s\t%s\t%s\t%s\t%s\n' "$id" "${space:-?}" "$last" "$app" "$title"
    done <<<"$list"
}

place() {
    local id space want app title moved=0

    while IFS=$'\t' read -r id space want app title; do
        [ -n "${id:-}" ] || continue
        if "$dinky" move-window-to-workspace "$want" --window-id "$id" >>"$log" 2>&1; then
            log "moved $app window $id: workspace $space -> $want ($title)"
            moved=$((moved + 1))
        else
            log "could not move $app window $id to workspace $want"
        fi
    done < <(plan)
    printf '%s' "$moved"
}

main() {
    # The app answers on a socket; give it a moment before the first pass.
    local waited=0 pass moved
    until "$dinky" list-workspaces --focused >/dev/null 2>&1; do
        [ "$waited" -ge 30 ] && { log 'dinky not answering; nothing assigned'; exit 0; }
        sleep 1
        waited=$((waited + 1))
    done

    for pass in "${passes[@]}"; do
        [ "$pass" -gt 0 ] && sleep "$pass"
        moved=$(place)
        log "pass ${pass}s: $moved window(s) moved"
    done
}

main
