#!/bin/bash

set -u

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
FEATURE_DIR="$SCRIPT_DIR/features"
MODE="normal"

UI_LANG=""   # de or en, see detect_language

BACKTITLE="Setup Assistant v1.0"

# Max visible entries in checklist before scrolling.
CHECKLIST_VISIBLE_ROWS=12
# Width of the main dialogs (welcome, categories, checklist, confirmation),
# computed from the feature titles, see checklist_width
DIALOG_WIDTH=70
# All checklist entries are padded to this length, so the (coloured) list area
# has the same width in every category; set in main() from the longest title
LABEL_WIDTH=0

FEATURE_FILES=()
FEATURE_IDS=()
FEATURE_NAMES=()
FEATURE_CATEGORIES=()
FEATURE_DESCS=()
FEATURE_TITLES=()
FEATURE_DEFAULTS=()
SELECTED_IDS=()
WELCOME_SHOWN=0
SORTED_CATEGORIES=()

report_errors=()

usage() {
    cat <<'EOF'
Usage: ./run.sh [--dry-run] [--lang de|en] [--help]

Modes:
  --dry-run  Print commands only
  --lang     Language of the menu (default: from the system locale, English fallback)
EOF
}

# ---------------------------------------------------------------------------
# Language: German if the system locale is German, English otherwise
# ---------------------------------------------------------------------------

declare -A MSG=()

detect_language() {
    local value
    # same order as gettext: LANGUAGE, LC_ALL, LC_MESSAGES, LANG
    for value in "${LANGUAGE:-}" "${LC_ALL:-}" "${LC_MESSAGES:-}" "${LANG:-}"; do
        [ -n "$value" ] || continue
        case "$value" in
            de|de[_.:@-]*) printf 'de'; return ;;
            *) printf 'en'; return ;;
        esac
    done
    printf 'en'
}

load_messages() {
    if [ "$UI_LANG" = "de" ]; then
        MSG=(
            [title]="System-Konfiguration"
            [no_feature_dir]="Fehler: Feature-Verzeichnis fehlt: %s"
            [no_features]="Fehler: Keine Feature-Dateien gefunden in %s"
            [missing_fields]="Fehler: Pflichtfelder fehlen in %s"
            [expected_fields]="Erwartet: FEATURE_ID, FEATURE_NAME, FEATURE_CATEGORY, FEATURE_DESC"
            [missing_run]="Fehler: run_feature() fehlt in %s"
            [bad_id]="Fehler: Ungültige FEATURE_ID '%s' in %s"
            [bad_id_hint]="Erlaubt: Buchstaben, Zahlen, Punkt, Unterstrich, Minus"
            [dup_id]="Fehler: Doppelte FEATURE_ID '%s'"
            [cancel_question]="Wirklich abbrechen?"
            [cancel_yes]="Ja, abbrechen"
            [back]="Zurück"
            [apply]="Übernehmen"
            [discard]="Verwerfen"
            [category]="Kategorie: %s"
            [no_whiptail]="Fehler: whiptail wurde nicht gefunden. Bitte installieren."
            [welcome]="Kategorie-Menü: Wähle eine Kategorie zum Bearbeiten.\n\nWenn alles passt, wähle WEITER."
            [mode]="Modus: %s"
            [category_entry]="%s (%s/%s ausgewählt)"
            [next_tag]="WEITER"
            [next]="Auswahl bestätigen und fortfahren"
            [categories]="Kategorien"
            [cancelled]="Abgebrochen."
            [nothing_selected]="Keine Funktionen ausgewählt. Ende."
            [no_tempfile]="Fehler: Konnte temporäre Datei für Vorschau nicht erstellen."
            [confirm]="Auswahl bestätigen?\n\nFunktionen gesamt: %s"
            [choose_action]="Aktion wählen:"
            [install_tag]="INSTALLIEREN"
            [install]="Auswahl bestätigen und installieren"
            [details_tag]="DETAILS"
            [details]="Details anzeigen"
            [back_tag]="ZURÜCK"
            [back_to_categories]="Zurück zur Kategorie-Auswahl"
            [step_apt_update]="=== Paketlisten aktualisieren ==="
            [step_prereq]="=== Benötigte Pakete installieren ==="
            [step_run]="=== Ausführung ==="
            [step_run_mode]="=== Ausführung (%s) ==="
            [step_cinnamon]="=== Cinnamon neu starten ==="
            [step_nemo]="=== Nemo schließen ==="
            [step_report]="=== Kurzbericht ==="
            [dry_apt_update]="[DRY-RUN] würde die Paketlisten aktualisieren"
            [dry_prereq]="[DRY-RUN] würde benötigte Pakete installieren"
            [dry_feature]="[DRY-RUN] würde ausführen: %s (%s)"
            [dry_cinnamon]="[DRY-RUN] würde Cinnamon neu starten"
            [dry_nemo]="[DRY-RUN] würde Nemo schließen"
            [unknown_error]="Unbekannter Fehler"
            [report_selected]="Funktionen ausgewählt: %s"
            [report_ok_dry]="Funktionen ohne Fehler (simuliert): %s/%s"
            [report_ok]="Funktionen ohne Fehler: %s/%s"
            [report_failed]="Fehlgeschlagen: %s"
            [error_details]="Fehlerdetails:"
            [error]="  Fehler: %s"
            [done]="Fertig.\n\nFunktionen: %s\nErfolgreich: %s\nFehler: %s"
        )
    else
        MSG=(
            [title]="System configuration"
            [no_feature_dir]="Error: feature directory missing: %s"
            [no_features]="Error: no feature files found in %s"
            [missing_fields]="Error: required fields missing in %s"
            [expected_fields]="Expected: FEATURE_ID, FEATURE_NAME, FEATURE_CATEGORY, FEATURE_DESC"
            [missing_run]="Error: run_feature() missing in %s"
            [bad_id]="Error: invalid FEATURE_ID '%s' in %s"
            [bad_id_hint]="Allowed: letters, digits, dot, underscore, minus"
            [dup_id]="Error: duplicate FEATURE_ID '%s'"
            [cancel_question]="Really cancel?"
            [cancel_yes]="Yes, cancel"
            [back]="Back"
            [apply]="Apply"
            [discard]="Discard"
            [category]="Category: %s"
            [no_whiptail]="Error: whiptail not found. Please install it."
            [welcome]="Category menu: choose a category to edit.\n\nWhen everything is fine, choose NEXT."
            [mode]="Mode: %s"
            [category_entry]="%s (%s/%s selected)"
            [next_tag]="NEXT"
            [next]="Confirm selection and continue"
            [categories]="Categories"
            [cancelled]="Cancelled."
            [nothing_selected]="No features selected. Exiting."
            [no_tempfile]="Error: could not create a temporary file for the preview."
            [confirm]="Confirm selection?\n\nFeatures in total: %s"
            [choose_action]="Choose an action:"
            [install_tag]="INSTALL"
            [install]="Confirm selection and install"
            [details_tag]="DETAILS"
            [details]="Show details"
            [back_tag]="BACK"
            [back_to_categories]="Back to the category selection"
            [step_apt_update]="=== Update apt ==="
            [step_prereq]="=== Install prerequisites ==="
            [step_run]="=== Running ==="
            [step_run_mode]="=== Running (%s) ==="
            [step_cinnamon]="=== Restart cinnamon ==="
            [step_nemo]="=== Close nemo ==="
            [step_report]="=== Summary ==="
            [dry_apt_update]="[DRY-RUN] would update apt"
            [dry_prereq]="[DRY-RUN] would install prerequisites"
            [dry_feature]="[DRY-RUN] would run feature: %s (%s)"
            [dry_cinnamon]="[DRY-RUN] would restart cinnamon"
            [dry_nemo]="[DRY-RUN] would close nemo"
            [unknown_error]="Unknown error"
            [report_selected]="Features selected: %s"
            [report_ok_dry]="Features without errors (simulated): %s/%s"
            [report_ok]="Features without errors: %s/%s"
            [report_failed]="Failed features: %s"
            [error_details]="Error details:"
            [error]="  Error: %s"
            [done]="Done.\n\nFeatures: %s\nSuccessful: %s\nErrors: %s"
        )
    fi
}

# msg KEY [ARGS...]: translated text, %s placeholders filled with ARGS
msg() {
    local key="$1"
    shift
    # shellcheck disable=SC2059
    printf "${MSG[$key]}" "$@"
}

category_label() {
    if [ "$UI_LANG" = "de" ]; then
        case "$1" in
            Settings) printf 'Einstellungen' ;;
            Media) printf 'Medien' ;;
            Fonts) printf 'Schriftarten' ;;
            Printer/Scanner) printf 'Drucker/Scanner' ;;
            Wallpaper) printf 'Hintergrundbilder' ;;
            *) printf '%s' "$1" ;;
        esac
    else
        printf '%s' "$1"
    fi
}

to_lower() {
    printf '%s' "$1" | tr '[:upper:]' '[:lower:]'
}

normalize_default_state() {
    local value
    value=$(to_lower "${1:-false}")

    case "$value" in
        true|1|on|yes) printf 'on' ;;
        false|0|off|no|"") printf 'off' ;;
        *) printf 'off' ;;
    esac
}

contains_value() {
    local needle="$1"
    shift
    local item
    for item in "$@"; do
        [ "$item" = "$needle" ] && return 0
    done
    return 1
}

remove_value_from_array() {
    local needle="$1"
    shift
    local item
    local new_values=()
    for item in "$@"; do
        if [ "$item" != "$needle" ]; then
            new_values+=("$item")
        fi
    done
    SELECTED_IDS=("${new_values[@]}")
}

get_feature_index_by_id() {
    local id="$1"
    local i
    for ((i = 0; i < ${#FEATURE_IDS[@]}; i++)); do
        if [ "${FEATURE_IDS[$i]}" = "$id" ]; then
            printf '%s' "$i"
            return 0
        fi
    done
    return 1
}

parse_args() {
    while [ "$#" -gt 0 ]; do
        case "$1" in
            --dry-run) MODE="dry-run" ;;
            --lang)
                case "${2:-}" in
                    de|en) UI_LANG="$2"; shift ;;
                    *) echo "--lang: de or en"; usage; exit 1 ;;
                esac
                ;;
            --help|-h)
                usage
                exit 0
                ;;
            *)
                echo "Unknown argument: $1"
                usage
                exit 1
                ;;
        esac
        shift
    done
}

load_features() {
    if [ ! -d "$FEATURE_DIR" ]; then
        msg no_feature_dir "$FEATURE_DIR"; echo
        exit 1
    fi

    local file
    for file in "$FEATURE_DIR"/*.feature.sh; do
        [ -e "$file" ] || continue
        FEATURE_FILES+=("$file")
    done

    if [ "${#FEATURE_FILES[@]}" -eq 0 ]; then
        msg no_features "$FEATURE_DIR"; echo
        exit 1
    fi

    local FEATURE_ID FEATURE_NAME FEATURE_CATEGORY FEATURE_DESC FEATURE_DEFAULT
    local FEATURE_TITLE_EN FEATURE_TITLE_DE title
    local idx

    for file in "${FEATURE_FILES[@]}"; do
        FEATURE_ID=""
        FEATURE_NAME=""
        FEATURE_CATEGORY=""
        FEATURE_DESC=""
        FEATURE_DEFAULT="false"
        FEATURE_TITLE_EN=""
        FEATURE_TITLE_DE=""
        unset -f run_feature

        # shellcheck source=/dev/null
        . "$file"

        if [ -z "${FEATURE_ID:-}" ] || [ -z "${FEATURE_NAME:-}" ] || [ -z "${FEATURE_CATEGORY:-}" ] || [ -z "${FEATURE_DESC:-}" ]; then
            msg missing_fields "$file"; echo
            msg expected_fields; echo
            exit 1
        fi

        if ! declare -F run_feature >/dev/null 2>&1; then
            msg missing_run "$file"; echo
            exit 1
        fi

        if ! [[ "$FEATURE_ID" =~ ^[A-Za-z0-9._-]+$ ]]; then
            msg bad_id "$FEATURE_ID" "$file"; echo
            msg bad_id_hint; echo
            exit 1
        fi

        if contains_value "$FEATURE_ID" "${FEATURE_IDS[@]}"; then
            msg dup_id "$FEATURE_ID"; echo
            exit 1
        fi

        FEATURE_IDS+=("$FEATURE_ID")
        FEATURE_NAMES+=("$FEATURE_NAME")
        FEATURE_CATEGORIES+=("$FEATURE_CATEGORY")
        FEATURE_DESCS+=("$FEATURE_DESC")
        # Short title in the UI language (max. ~50 characters for the checklist)
        if [ "$UI_LANG" = "de" ]; then title="$FEATURE_TITLE_DE"; else title="$FEATURE_TITLE_EN"; fi
        [ -n "$title" ] || title="$FEATURE_NAME - $FEATURE_DESC"
        FEATURE_TITLES+=("$title")
        FEATURE_DEFAULTS+=("$(normalize_default_state "${FEATURE_DEFAULT:-false}")")
    done

    for ((idx = 0; idx < ${#FEATURE_IDS[@]}; idx++)); do
        if [ "${FEATURE_DEFAULTS[$idx]}" = "on" ]; then
            SELECTED_IDS+=("${FEATURE_IDS[$idx]}")
        fi
    done
}

# One width for the main dialogs, so the box keeps its size when moving between them:
# longest title + checkbox, scroll bar and frame; not narrower than the
# prompt/buttons need, not wider than the terminal.
# Length of the longest feature title + 2 spaces of room on the right
label_width() {
    local title longest=0
    for title in "${FEATURE_TITLES[@]}"; do
        [ "${#title}" -gt "$longest" ] && longest=${#title}
    done
    printf '%s' "$((longest + 2))"
}

# Pad $1 with spaces to LABEL_WIDTH characters (${#} counts characters, not bytes)
pad_label() {
    local text="$1"
    while [ "${#text}" -lt "$LABEL_WIDTH" ]; do
        text="$text "
    done
    printf '%s' "$text"
}

checklist_width() {
    local title longest=0 width cols
    for title in "${FEATURE_TITLES[@]}"; do
        [ "${#title}" -gt "$longest" ] && longest=${#title}
    done
    width=$((longest + 18))
    [ "$width" -lt 60 ] && width=60
    [ "$width" -gt 90 ] && width=90
    cols=$(tput cols 2>/dev/null || echo 80)
    [ "$width" -gt $((cols - 4)) ] && width=$((cols - 4))
    printf '%s' "$width"
}

build_sorted_categories() {
    local categories=()
    local category

    for category in "${FEATURE_CATEGORIES[@]}"; do
        if ! contains_value "$category" "${categories[@]}"; then
            categories+=("$category")
        fi
    done

    SORTED_CATEGORIES=()
    while IFS= read -r category; do
        [ -n "$category" ] && SORTED_CATEGORIES+=("$category")
    done < <(printf '%s\n' "${categories[@]}" | LC_ALL=C sort)
}

category_totals() {
    local category="$1"
    local total=0
    local selected=0
    local i

    for ((i = 0; i < ${#FEATURE_IDS[@]}; i++)); do
        if [ "${FEATURE_CATEGORIES[$i]}" = "$category" ]; then
            total=$((total + 1))
            if contains_value "${FEATURE_IDS[$i]}" "${SELECTED_IDS[@]}"; then
                selected=$((selected + 1))
            fi
        fi
    done

    printf '%s|%s' "$selected" "$total"
}

confirm_cancel() {
    local text="${1:-$(msg cancel_question)}"

    whiptail --title "$(msg title)" --backtitle "$BACKTITLE" \
        --defaultno --yes-button "$(msg cancel_yes)" --no-button "$(msg back)" \
        --yesno "$text" 8 55
}

edit_category_selection() {
    local category="$1"
    local checklist_args=()
    local current_ids=()
    local i
    local feature_state
    local list_height
    local menu_height
    local selection
    local cleaned
    local selected_in_category=()
    local id
    local item_count

    for ((i = 0; i < ${#FEATURE_IDS[@]}; i++)); do
        if [ "${FEATURE_CATEGORIES[$i]}" = "$category" ]; then
            current_ids+=("${FEATURE_IDS[$i]}")

            feature_state="${FEATURE_DEFAULTS[$i]}"
            if contains_value "${FEATURE_IDS[$i]}" "${SELECTED_IDS[@]}"; then
                feature_state="on"
            fi

            checklist_args+=("${FEATURE_IDS[$i]}" "$(pad_label "${FEATURE_TITLES[$i]}")" "$feature_state")
        fi
    done

    item_count=${#current_ids[@]}
    if [ "$item_count" -gt "$CHECKLIST_VISIBLE_ROWS" ]; then
        list_height=$CHECKLIST_VISIBLE_ROWS
    else
        list_height=$item_count
    fi
    [ "$list_height" -lt 6 ] && list_height=6
    menu_height=$((list_height + 9))
    [ "$menu_height" -gt 24 ] && menu_height=24

    selection=$(whiptail --title "$(msg title)" --backtitle "$BACKTITLE" \
        --ok-button "$(msg apply)" --cancel-button "$(msg discard)" \
        --notags --checklist "$(msg category "$(category_label "$category")")" "$menu_height" "$DIALOG_WIDTH" "$list_height" \
        "${checklist_args[@]}" \
        3>&1 1>&2 2>&3)

    if [ $? -ne 0 ]; then
        return 1
    fi

    selected_in_category=()
    cleaned=$(printf '%s' "$selection" | tr -d '"')
    if [ -n "$cleaned" ]; then
        for id in $cleaned; do
            selected_in_category+=("$id")
        done
    fi

    for id in "${current_ids[@]}"; do
        if contains_value "$id" "${selected_in_category[@]}"; then
            if ! contains_value "$id" "${SELECTED_IDS[@]}"; then
                SELECTED_IDS+=("$id")
            fi
        else
            remove_value_from_array "$id" "${SELECTED_IDS[@]}"
        fi
    done

    return 0
}

run_selection_hub() {
    if ! command -v whiptail >/dev/null 2>&1; then
        msg no_whiptail; echo
        exit 1
    fi

    build_sorted_categories

    local welcome_msg
    welcome_msg=$(msg welcome)
    if [ "$MODE" = "dry-run" ]; then
        welcome_msg="$welcome_msg\n$(msg mode "$MODE")"
    fi

    if [ "$WELCOME_SHOWN" -eq 0 ]; then
        whiptail --title "$(msg title)" --backtitle "$BACKTITLE" \
            --msgbox "$welcome_msg" 12 "$DIALOG_WIDTH"
        WELCOME_SHOWN=1
    fi

    local menu_args=()
    local selection
    local i
    local category
    local stats
    local selected
    local total

    while true; do
        menu_args=()

        for ((i = 0; i < ${#SORTED_CATEGORIES[@]}; i++)); do
            category="${SORTED_CATEGORIES[$i]}"
            stats=$(category_totals "$category")
            selected=${stats%%|*}
            total=${stats##*|}
            menu_args+=("$i" "$(msg category_entry "$(category_label "$category")" "$selected" "$total")")
        done

        menu_args+=("$(msg next_tag)" "$(msg next)")

        selection=$(whiptail --title "$(msg title)" --backtitle "$BACKTITLE" \
            --menu "$(msg categories)" 20 "$DIALOG_WIDTH" 10 \
            "${menu_args[@]}" \
            3>&1 1>&2 2>&3)

        if [ $? -ne 0 ]; then
            if confirm_cancel; then
                msg cancelled; echo
                exit 1
            fi
            continue
        fi

        if [ "$selection" = "$(msg next_tag)" ]; then
            break
        fi

        category="${SORTED_CATEGORIES[$selection]}"
        if ! edit_category_selection "$category"; then
            continue
        fi
    done
}

confirm_selection() {
    local selected_count="${#SELECTED_IDS[@]}"
    local id
    local idx
    local preview_file
    local action

    if [ "$selected_count" -eq 0 ]; then
        whiptail --title "$(msg title)" --backtitle "$BACKTITLE" \
            --msgbox "$(msg nothing_selected)" 8 45
        exit 0
    fi

    preview_file=$(mktemp)
    if [ -z "$preview_file" ] || [ ! -f "$preview_file" ]; then
        msg no_tempfile; echo
        exit 1
    fi

    {
        for id in "${SELECTED_IDS[@]}"; do
            idx=$(get_feature_index_by_id "$id")
            printf -- '- %s\n' "${FEATURE_TITLES[$idx]}"
        done
    } > "$preview_file"

    while true; do
        local menu_prompt
        menu_prompt=$(msg confirm "$selected_count")
        if [ "$MODE" = "dry-run" ]; then
            menu_prompt="$menu_prompt\n$(msg mode "$MODE")"
        fi
        menu_prompt="$menu_prompt\n\n$(msg choose_action)"

        action=$(whiptail --title "$(msg title)" --backtitle "$BACKTITLE" \
            --menu "$menu_prompt" 16 "$DIALOG_WIDTH" 3 \
            "$(msg install_tag)" "$(msg install)" \
            "$(msg details_tag)" "$(msg details)" \
            "$(msg back_tag)" "$(msg back_to_categories)" \
            3>&1 1>&2 2>&3)

        if [ $? -ne 0 ]; then
            if confirm_cancel; then
                rm -f "$preview_file"
                msg cancelled; echo
                exit 1
            fi
            continue
        fi

        case "$action" in
            "$(msg install_tag)")
                break
                ;;
            "$(msg details_tag)")
                whiptail --title "$(msg title)" --backtitle "$BACKTITLE" \
                    --scrolltext --textbox "$preview_file" 24 100
                ;;
            "$(msg back_tag)")
                rm -f "$preview_file"
                return 1
                ;;
        esac
    done

    rm -f "$preview_file"
}

run_selected_features() {
    local selected_count="${#SELECTED_IDS[@]}"
    local feature_success_count=0
    local feature_fail_count=0

    local id idx feature_name feature_file
    local feature_ok
    local output
    local first_line

    echo ""
    msg step_apt_update; echo
    if [ "$MODE" = "dry-run" ]; then
        msg dry_apt_update; echo
    else
        sudo apt-get update -y
    fi

    echo ""
    msg step_prereq; echo
    if [ "$MODE" = "dry-run" ]; then
        msg dry_prereq; echo
    else
        sudo apt-get install -y jq moreutils curl unzip
    fi

    echo ""
    if [ "$MODE" = "dry-run" ]; then
        msg step_run_mode "$MODE"; echo
    else
        msg step_run; echo
    fi

    for id in "${SELECTED_IDS[@]}"; do
        idx=$(get_feature_index_by_id "$id")
        feature_name="${FEATURE_TITLES[$idx]}"
        feature_file="${FEATURE_FILES[$idx]}"

        feature_ok=1
        echo ""
        echo "[$id] $feature_name"

        if [ "$MODE" = "dry-run" ]; then
            msg dry_feature "$id" "$feature_name"; echo
        elif output=$(bash -c ". \"$feature_file\" && run_feature </dev/tty >/dev/tty"); then
        # elif output=$(bash -c ". \"$feature_file\" && run_feature" 2>&1); then
            echo "[OK]"
        else
            echo "[ERR] $output"
            feature_ok=0

            first_line="${output%%$'\n'*}"
            [ -z "$first_line" ] && first_line=$(msg unknown_error)
            report_errors+=("$id|run_feature|$first_line")
        fi

        if [ "$feature_ok" -eq 1 ]; then
            feature_success_count=$((feature_success_count + 1))
        else
            feature_fail_count=$((feature_fail_count + 1))
        fi
    done

    echo ""
    msg step_cinnamon; echo
    if [ "$MODE" = "dry-run" ]; then
        msg dry_cinnamon; echo
    else
        cinnamon --replace > /dev/null 2>&1 & disown
    fi

    echo ""
    msg step_nemo; echo
    if [ "$MODE" = "dry-run" ]; then
        msg dry_nemo; echo
    else
        nemo -q
    fi

    echo ""
    msg step_report; echo
    if [ "$MODE" = "dry-run" ]; then
        msg mode "$MODE"; echo
    fi
    msg report_selected "$selected_count"; echo
    if [ "$MODE" = "dry-run" ]; then
        msg report_ok_dry "$feature_success_count" "$selected_count"; echo
    else
        msg report_ok "$feature_success_count" "$selected_count"; echo
        msg report_failed "$feature_fail_count"; echo
    fi

    if [ "${#report_errors[@]}" -gt 0 ]; then
        echo ""
        msg error_details; echo
        local err
        local err_feature
        local err_cmd
        local err_msg
        for err in "${report_errors[@]}"; do
            err_feature=${err%%|*}
            err=${err#*|}
            err_cmd=${err%%|*}
            err_msg=${err#*|}
            echo "- [$err_feature] $err_cmd"
            msg error "$err_msg"; echo
        done
    fi

    whiptail --title "$(msg title)" --backtitle "$BACKTITLE" \
        --msgbox "$(msg done "$selected_count" "$feature_success_count" "$feature_fail_count")" 12 50
}

main() {
    parse_args "$@"
    [ -n "$UI_LANG" ] || UI_LANG=$(detect_language)
    load_messages
    load_features
    LABEL_WIDTH=$(label_width)
    DIALOG_WIDTH=$(checklist_width)
    while true; do
        run_selection_hub
        if confirm_selection; then
            break
        fi
    done
    run_selected_features
}

main "$@"
