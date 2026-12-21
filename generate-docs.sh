#!/usr/bin/env bash
#
# Generate the feature documentation (English + German) from features/*.feature.sh
#
# Optional fields read from each feature file (in addition to the FEATURE_* fields
# that run.sh uses):
#   FEATURE_DOC_EN / FEATURE_DOC_DE   Explanation of what the feature does
#   FEATURE_GUI_EN / FEATURE_GUI_DE   Where the same setting can be changed in the GUI
#
# Usage: ./generate-docs.sh [--check]

set -u

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
FEATURE_DIR="$SCRIPT_DIR/features"
DOCS_DIR="$SCRIPT_DIR/docs"
MODE="write"

usage() {
    cat <<'EOF'
Usage: ./generate-docs.sh [--check] [--help]

Generates docs/FEATURES.en.md and docs/FEATURES.de.md from features/*.feature.sh

  --check  Do not write anything. Exit 1 if a feature has no FEATURE_DOC_EN/DE
           or if the files in docs/ are not up to date.
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --check) MODE="check" ;;
        --help|-h) usage; exit 0 ;;
        *) echo "Unknown argument: $1"; usage; exit 1 ;;
    esac
    shift
done

FEATURE_FILES=()
FEATURE_IDS=()
FEATURE_NAMES=()
FEATURE_CATEGORIES=()
FEATURE_DESCS=()
FEATURE_DEFAULTS=()
FEATURE_DOCS_EN=()
FEATURE_DOCS_DE=()
FEATURE_GUIS_EN=()
FEATURE_GUIS_DE=()
MISSING_DOCS=()

is_default_on() {
    case "$(printf '%s' "${1:-false}" | tr '[:upper:]' '[:lower:]')" in
        true|1|on|yes) return 0 ;;
        *) return 1 ;;
    esac
}

load_features() {
    local file
    for file in "$FEATURE_DIR"/*.feature.sh; do
        [ -e "$file" ] || continue

        # Only the variables are needed, so the file is sourced in a subshell
        # which prints them NUL-separated (values may contain newlines).
        local -a fields=()
        local field
        while IFS= read -r -d '' field; do
            fields+=("$field")
        done < <(
            FEATURE_ID="" FEATURE_NAME="" FEATURE_CATEGORY="" FEATURE_DESC=""
            FEATURE_DEFAULT="false"
            FEATURE_DOC_EN="" FEATURE_DOC_DE="" FEATURE_GUI_EN="" FEATURE_GUI_DE=""
            # shellcheck source=/dev/null
            . "$file" >/dev/null 2>&1
            printf '%s\0' "$FEATURE_ID" "$FEATURE_NAME" "$FEATURE_CATEGORY" "$FEATURE_DESC" \
                "$FEATURE_DEFAULT" "$FEATURE_DOC_EN" "$FEATURE_DOC_DE" "$FEATURE_GUI_EN" "$FEATURE_GUI_DE"
        )

        if [ "${#fields[@]}" -ne 9 ] || [ -z "${fields[0]}" ]; then
            echo "Error: could not read feature fields from $file" >&2
            exit 1
        fi

        FEATURE_FILES+=("$file")
        FEATURE_IDS+=("${fields[0]}")
        FEATURE_NAMES+=("${fields[1]}")
        FEATURE_CATEGORIES+=("${fields[2]}")
        FEATURE_DESCS+=("${fields[3]}")
        FEATURE_DEFAULTS+=("${fields[4]}")
        FEATURE_DOCS_EN+=("${fields[5]}")
        FEATURE_DOCS_DE+=("${fields[6]}")
        FEATURE_GUIS_EN+=("${fields[7]}")
        FEATURE_GUIS_DE+=("${fields[8]}")

        [ -z "${fields[5]}" ] && MISSING_DOCS+=("${fields[0]}: FEATURE_DOC_EN")
        [ -z "${fields[6]}" ] && MISSING_DOCS+=("${fields[0]}: FEATURE_DOC_DE")
    done

    if [ "${#FEATURE_IDS[@]}" -eq 0 ]; then
        echo "Error: no feature files found in $FEATURE_DIR" >&2
        exit 1
    fi
}

category_de() {
    case "$1" in
        Settings) printf 'Einstellungen' ;;
        Media) printf 'Medien' ;;
        Fonts) printf 'Schriftarten' ;;
        Printer) printf 'Drucker' ;;
        Wallpaper) printf 'Hintergrundbilder' ;;
        *) printf '%s' "$1" ;;
    esac
}

# Print run_feature() exactly as written in the file (incl. comments)
feature_source() {
    awk '/^run_feature\(\) *\{/ {p=1} p {print} p && /^\}/ {exit}' "$1"
}

# Escape characters that would break a Markdown table cell
table_cell() {
    printf '%s' "$1" | tr '\n' ' ' | sed 's/|/\\|/g'
}

render() {
    local lang="$1"
    local i category categories cat_title label_desc
    local doc gui name rel_file

    local t_title t_intro t_other t_generated t_feature t_desc t_preselected
    local t_yes t_no t_gui t_what t_commands t_file t_missing t_toc
    if [ "$lang" = "de" ]; then
        t_title="Linux Mint Cinnamon Nachinstallations-Skript – Funktionen"
        t_intro="Diese Seite beschreibt alle Funktionen, die \`run.sh\` anbietet: was sie bewirken, wo man die Einstellung auch in der grafischen Oberfläche findet, und ob sie im Auswahlmenü standardmäßig vorausgewählt ist. Einstellungen gelten für das Benutzerkonto, mit dem das Skript ausgeführt wird."
        t_other="🇬🇧 [English version](FEATURES.en.md)"
        t_generated="Automatisch erzeugt von \`generate-docs.sh\` – bitte nicht von Hand bearbeiten, sondern die \`FEATURE_DOC_*\`/\`FEATURE_GUI_*\`-Felder in \`features/*.feature.sh\` ändern."
        t_feature="Funktion"; t_desc="Kurzbeschreibung"; t_preselected="Vorausgewählt"
        t_yes="✅ Ja"; t_no="⬜ Nein"
        t_gui="In der Oberfläche"; t_what="Was passiert"
        t_commands="Ausgeführte Befehle"; t_file="Datei"
        t_missing="_Noch keine Beschreibung vorhanden._"
        t_toc="Kategorien"
    else
        t_title="Linux Mint Cinnamon post install script – Features"
        t_intro="This page describes every feature offered by \`run.sh\`: what it does, where the same setting can be found in the graphical interface, and whether it is preselected in the selection menu. Settings apply to the user account that runs the script."
        t_other="🇩🇪 [Deutsche Version](FEATURES.de.md)"
        t_generated="Generated by \`generate-docs.sh\` – do not edit by hand, change the \`FEATURE_DOC_*\`/\`FEATURE_GUI_*\` fields in \`features/*.feature.sh\` instead."
        t_feature="Feature"; t_desc="Short description"; t_preselected="Preselected"
        t_yes="✅ Yes"; t_no="⬜ No"
        t_gui="In the GUI"; t_what="What it does"
        t_commands="Executed commands"; t_file="File"
        t_missing="_No description yet._"
        t_toc="Categories"
    fi

    categories=$(printf '%s\n' "${FEATURE_CATEGORIES[@]}" | LC_ALL=C sort -u)

    printf '# %s\n\n' "$t_title"
    printf '%s\n\n' "$t_other"
    printf '> %s\n\n' "$t_generated"
    printf '%s\n\n' "$t_intro"

    printf '## %s\n\n' "$t_toc"
    while IFS= read -r category; do
        cat_title="$category"
        [ "$lang" = "de" ] && cat_title=$(category_de "$category")
        printf -- '- [%s](#category-%s)\n' "$cat_title" "$(to_anchor "$category")"
    done <<< "$categories"
    printf '\n'

    while IFS= read -r category; do
        cat_title="$category"
        [ "$lang" = "de" ] && cat_title=$(category_de "$category")

        printf '<a id="category-%s"></a>\n\n' "$(to_anchor "$category")"
        printf '## %s\n\n' "$cat_title"
        printf '| %s | %s | %s |\n|---|---|---|\n' "$t_feature" "$t_desc" "$t_preselected"
        for ((i = 0; i < ${#FEATURE_IDS[@]}; i++)); do
            [ "${FEATURE_CATEGORIES[$i]}" = "$category" ] || continue
            printf '| [%s](#%s) | %s | %s |\n' \
                "$(table_cell "${FEATURE_NAMES[$i]}")" "${FEATURE_IDS[$i]}" \
                "$(table_cell "${FEATURE_DESCS[$i]}")" \
                "$(is_default_on "${FEATURE_DEFAULTS[$i]}" && echo "$t_yes" || echo "$t_no")"
        done
        printf '\n'

        for ((i = 0; i < ${#FEATURE_IDS[@]}; i++)); do
            [ "${FEATURE_CATEGORIES[$i]}" = "$category" ] || continue

            if [ "$lang" = "de" ]; then
                doc="${FEATURE_DOCS_DE[$i]}"; gui="${FEATURE_GUIS_DE[$i]}"
            else
                doc="${FEATURE_DOCS_EN[$i]}"; gui="${FEATURE_GUIS_EN[$i]}"
            fi
            name="${FEATURE_NAMES[$i]}"
            label_desc="${FEATURE_DESCS[$i]}"
            rel_file="${FEATURE_FILES[$i]#"$SCRIPT_DIR"/}"

            printf '<a id="%s"></a>\n\n' "${FEATURE_IDS[$i]}"
            printf '### %s – %s\n\n' "$name" "$label_desc"
            printf -- '- **%s:** %s\n' "$t_preselected" \
                "$(is_default_on "${FEATURE_DEFAULTS[$i]}" && echo "$t_yes" || echo "$t_no")"
            [ -n "$gui" ] && printf -- '- **%s:** %s\n' "$t_gui" "$gui"
            printf -- '- **%s:** [`%s`](../%s)\n\n' "$t_file" "${rel_file##*/}" "$rel_file"
            printf '**%s:** %s\n\n' "$t_what" "${doc:-$t_missing}"
            if [ -f "$DOCS_DIR/screenshots/$lang/${FEATURE_IDS[$i]}.png" ]; then
                printf '![%s](screenshots/%s/%s.png)\n\n' \
                    "$(table_cell "${gui:-$name}" | sed 's/[][]//g')" "$lang" "${FEATURE_IDS[$i]}"
            fi
            printf '<details>\n<summary>%s</summary>\n\n```bash\n' "$t_commands"
            feature_source "${FEATURE_FILES[$i]}"
            printf '```\n\n</details>\n\n'
        done
    done <<< "$categories"
}

to_anchor() {
    printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9-' '-'
}

load_features

status=0
if [ "${#MISSING_DOCS[@]}" -gt 0 ]; then
    echo "Warning: missing documentation fields:" >&2
    printf '  - %s\n' "${MISSING_DOCS[@]}" >&2
    [ "$MODE" = "check" ] && status=1
fi

for lang in en de; do
    target="$DOCS_DIR/FEATURES.$lang.md"
    if [ "$MODE" = "check" ]; then
        if ! diff -q <(render "$lang") "$target" >/dev/null 2>&1; then
            echo "Out of date: ${target#"$SCRIPT_DIR"/} (run ./generate-docs.sh)" >&2
            status=1
        fi
    else
        mkdir -p "$DOCS_DIR"
        render "$lang" > "$target"
        echo "Written: ${target#"$SCRIPT_DIR"/}"
    fi
done

exit "$status"
