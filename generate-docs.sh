#!/usr/bin/env bash
#
# Generate the feature documentation (English + German) from features/*.feature.sh
#
# Optional fields read from each feature file (in addition to the FEATURE_* fields
# that run.sh uses):
#   FEATURE_DOC_EN / FEATURE_DOC_DE   Explanation of what the feature does
#   FEATURE_GUI_EN / FEATURE_GUI_DE   Where the same setting can be changed in the GUI
#   FEATURE_TITLE_EN / FEATURE_TITLE_DE  Short title (max. 50 characters, also used
#                                        in the run.sh menu)
#
# Also builds two PDFs per language with WeasyPrint (layout: docs/overview.css):
#   docs/FEATURES.<lang>.pdf           detailed, one feature per row, full screenshots
#   docs/FEATURES-OVERVIEW.<lang>.pdf  short overview, two columns, cropped screenshots
#
# Usage: ./generate-docs.sh [--check] [--no-print]

set -u

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
FEATURE_DIR="$SCRIPT_DIR/features"
DOCS_DIR="$SCRIPT_DIR/docs"
MODE="write"
PRINT=1

usage() {
    cat <<'EOF'
Usage: ./generate-docs.sh [--check] [--no-print] [--help]

Generates docs/FEATURES.en.md and docs/FEATURES.de.md from features/*.feature.sh.
With WeasyPrint and ImageMagick it also builds the PDFs docs/FEATURES.<lang>.pdf
(detailed) and docs/FEATURES-OVERVIEW.<lang>.pdf (short overview).

  --check     Do not write anything. Exit 1 if a feature has no FEATURE_DOC_EN/DE
              or if the Markdown files in docs/ are not up to date.
  --no-print  Only write the Markdown files, no PDFs.
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --check) MODE="check" ;;
        --no-print) PRINT=0 ;;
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
FEATURE_TITLES_EN=()
FEATURE_TITLES_DE=()
FEATURE_DEFAULTS=()
FEATURE_DOCS_EN=()
FEATURE_DOCS_DE=()
FEATURE_GUIS_EN=()
FEATURE_GUIS_DE=()
MISSING_DOCS=()
# The run.sh checklist (width 90, with scroll bar) has room for about 50 characters
MAX_TITLE=50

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
            FEATURE_TITLE_EN="" FEATURE_TITLE_DE=""
            # shellcheck source=/dev/null
            . "$file" >/dev/null 2>&1
            printf '%s\0' "$FEATURE_ID" "$FEATURE_NAME" "$FEATURE_CATEGORY" "$FEATURE_DESC" \
                "$FEATURE_DEFAULT" "$FEATURE_DOC_EN" "$FEATURE_DOC_DE" "$FEATURE_GUI_EN" "$FEATURE_GUI_DE" \
                "$FEATURE_TITLE_EN" "$FEATURE_TITLE_DE"
        )

        if [ "${#fields[@]}" -ne 11 ] || [ -z "${fields[0]}" ]; then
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
        FEATURE_TITLES_EN+=("${fields[9]}")
        FEATURE_TITLES_DE+=("${fields[10]}")

        [ -z "${fields[5]}" ] && MISSING_DOCS+=("${fields[0]}: FEATURE_DOC_EN")
        [ -z "${fields[6]}" ] && MISSING_DOCS+=("${fields[0]}: FEATURE_DOC_DE")
        [ -z "${fields[9]}" ] && MISSING_DOCS+=("${fields[0]}: FEATURE_TITLE_EN")
        [ -z "${fields[10]}" ] && MISSING_DOCS+=("${fields[0]}: FEATURE_TITLE_DE")
        [ "${#fields[9]}" -gt "$MAX_TITLE" ] && MISSING_DOCS+=("${fields[0]}: FEATURE_TITLE_EN longer than $MAX_TITLE characters")
        [ "${#fields[10]}" -gt "$MAX_TITLE" ] && MISSING_DOCS+=("${fields[0]}: FEATURE_TITLE_DE longer than $MAX_TITLE characters")
    done

    if [ "${#FEATURE_IDS[@]}" -eq 0 ]; then
        echo "Error: no feature files found in $FEATURE_DIR" >&2
        exit 1
    fi
}

# Short title of feature $1 in language $2 (fallback: "NAME – DESC")
feature_title() {
    local title
    if [ "$2" = "de" ]; then title="${FEATURE_TITLES_DE[$1]}"; else title="${FEATURE_TITLES_EN[$1]}"; fi
    [ -n "$title" ] || title="${FEATURE_NAMES[$1]} – ${FEATURE_DESCS[$1]}"
    printf '%s' "$title"
}

category_de() {
    case "$1" in
        Settings) printf 'Einstellungen' ;;
        Media) printf 'Medien' ;;
        Fonts) printf 'Schriftarten' ;;
        Printer/Scanner) printf 'Drucker/Scanner' ;;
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
    local i category categories cat_title
    local doc gui name rel_file

    local t_title t_intro t_other t_generated t_feature t_preselected
    local t_yes t_no t_gui t_what t_commands t_file t_missing t_toc
    if [ "$lang" = "de" ]; then
        t_title="Linux Mint Cinnamon Nachinstallations-Skript – Funktionen"
        t_intro="Diese Seite beschreibt alle Funktionen, die \`run.sh\` anbietet: was sie bewirken, wo man die Einstellung auch in der grafischen Oberfläche findet, und ob sie im Auswahlmenü standardmäßig vorausgewählt ist. Einstellungen gelten für das Benutzerkonto, mit dem das Skript ausgeführt wird."
        t_other="🇬🇧 [English version](FEATURES.en.md)"
        t_generated="Automatisch erzeugt von \`generate-docs.sh\` – bitte nicht von Hand bearbeiten, sondern die \`FEATURE_DOC_*\`/\`FEATURE_GUI_*\`-Felder in \`features/*.feature.sh\` ändern."
        t_feature="Funktion"; t_preselected="Vorausgewählt"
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
        t_feature="Feature"; t_preselected="Preselected"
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
        printf '| %s | %s |\n|---|---|\n' "$t_feature" "$t_preselected"
        for ((i = 0; i < ${#FEATURE_IDS[@]}; i++)); do
            [ "${FEATURE_CATEGORIES[$i]}" = "$category" ] || continue
            printf '| [%s](#%s) | %s |\n' \
                "$(table_cell "$(feature_title "$i" "$lang")")" "${FEATURE_IDS[$i]}" \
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
            rel_file="${FEATURE_FILES[$i]#"$SCRIPT_DIR"/}"

            printf '<a id="%s"></a>\n\n' "${FEATURE_IDS[$i]}"
            printf '### %s\n\n' "$(feature_title "$i" "$lang")"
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

# ---------------------------------------------------------------------------
# PDFs (HTML + docs/overview.css -> PDF with WeasyPrint)
# ---------------------------------------------------------------------------

html_escape() {
    printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' -e 's/"/\&quot;/g'
}

# Escaped text with `code` spans
html_text() {
    html_escape "$1" | sed -E 's/`([^`]+)`/<code>\1<\/code>/g'
}

# Title "Area: action" -> area in bold, action normal (no colon: all bold)
html_title() {
    local escaped
    escaped=$(html_escape "$1")
    if [[ "$escaped" == *": "* ]]; then
        printf '<b>%s:</b> <span class="action">%s</span>' "${escaped%%: *}" "${escaped#*: }"
    else
        printf '<b>%s</b>' "$escaped"
    fi
}

# GUI path "A → B → C" with styled separators; the last step is bold
html_gui() {
    local escaped
    escaped=$(html_escape "$1")
    printf '%s' "$escaped" | sed -E \
        -e 's/(.*) → (.*)$/\1 → <b>\2<\/b>/' \
        -e 's/ → / <span class="sep">›<\/span> /g'
}

# Crop a screenshot around its red frame (with some context), so the framed
# option is still readable in a small picture (scale: see img.shot in overview.css).
make_thumb() {
    local src="$1" dst="$2" bbox w h x y iw ih margin_x=80 margin_y=80
    read -r iw ih < <("$IM_IDENTIFY" -format '%w %h' "$src")
    bbox=$("$IM_CONVERT" "$src" -alpha off -fuzz 15% -fill black +opaque '#e01b24' \
        -fill white -opaque '#e01b24' -format '%@' info: 2>/dev/null)
    if [[ "$bbox" =~ ^([0-9]+)x([0-9]+)\+([0-9]+)\+([0-9]+)$ ]] \
            && [ "${BASH_REMATCH[1]}" -lt "$iw" ] && [ "${BASH_REMATCH[1]}" -gt 0 ]; then
        w=${BASH_REMATCH[1]}; h=${BASH_REMATCH[2]}; x=${BASH_REMATCH[3]}; y=${BASH_REMATCH[4]}
        x=$((x - margin_x)); y=$((y - margin_y))
        w=$((w + 2 * margin_x)); h=$((h + 2 * margin_y))
        [ "$x" -lt 0 ] && { w=$((w + x)); x=0; }
        [ "$y" -lt 0 ] && { h=$((h + y)); y=0; }
        "$IM_CONVERT" "$src" -crop "${w}x${h}+${x}+${y}" +repage -strip "$dst"
    else
        "$IM_CONVERT" "$src" -strip "$dst"
    fi
}

# Shown in the PDFs: when they were generated and where the project lives.
DOC_EPOCH="" REPO_URL=""

load_version_info() {
    DOC_EPOCH=$(date +%s)
    command -v git >/dev/null 2>&1 || return 0
    local url
    # git@github.com:user/repo.git or https://github.com/user/repo.git -> https://github.com/user/repo
    url=$(git -C "$SCRIPT_DIR" remote get-url origin 2>/dev/null)
    url=${url%.git}
    case "$url" in
        git@*:*) url="${url#git@}"; url="https://${url/://}" ;;
    esac
    case "$url" in
        https://*) REPO_URL="$url" ;;
    esac
}

# "Stand: 21.12.2026, 15:23" (de) / "As of 2026-12-21 15:23" (en)
version_line() {
    [ -n "$DOC_EPOCH" ] || return 0
    if [ "$1" = "de" ]; then
        printf 'Stand: %s' "$(date -d "@$DOC_EPOCH" '+%d.%m.%Y, %H:%M')"
    else
        printf 'As of %s' "$(date -d "@$DOC_EPOCH" '+%Y-%m-%d %H:%M')"
    fi
}

# render_pdf_html LANG TMPDIR MODE   (MODE: short = overview, long = detailed)
render_pdf_html() {
    local lang="$1" tmp="$2" mode="$3"
    local i category cat_title count doc gui img thumb on file

    local t_title t_intro t_on t_off t_gui t_legend_on t_legend_off t_features t_feature
    local t_check t_check_intro t_check_on t_check_off t_check_count t_file
    if [ "$lang" = "de" ]; then
        if [ "$mode" = "short" ]; then
            t_title="Linux Mint Cinnamon Nachinstallations-Skript – Kurzübersicht"
            t_intro="Alle Funktionen von <code>run.sh</code> auf einen Blick: was sie bewirken und wo man die Einstellung in der Oberfläche findet. Ausführliche Fassung mit großen Bildschirmfotos: FEATURES.de.pdf."
        else
            t_title="Linux Mint Cinnamon Nachinstallations-Skript – Funktionen"
            t_intro="Ausführliche Beschreibung aller Funktionen von <code>run.sh</code>: was sie bewirken, wo man die Einstellung in der Oberfläche findet, mit Bildschirmfoto. Kurzfassung: FEATURES-OVERVIEW.de.pdf. Einstellungen gelten für das Benutzerkonto, mit dem das Skript ausgeführt wird."
        fi
        t_file="Datei:"
        t_on="Vorausgewählt"; t_off="Optional"; t_gui="Oberfläche:"
        t_legend_on="im Auswahlmenü schon angehakt"; t_legend_off="nur bei Bedarf anhaken"
        t_features="Funktionen"; t_feature="Funktion"
        t_check="Standardauswahl"
        t_check_intro="So ist das Auswahlmenü von <code>run.sh</code> derzeit eingestellt. Was jede Funktion bewirkt, steht ab Seite 2."
        t_check_on="vorausgewählt – wird ausgeführt, wenn man nichts ändert"
        t_check_off="optional – nur bei Bedarf im Menü anhaken"
        t_check_count="%s von %s vorausgewählt"
    else
        if [ "$mode" = "short" ]; then
            t_title="Linux Mint Cinnamon post install script – Overview"
            t_intro="Every feature of <code>run.sh</code> at a glance: what it does and where the setting is found in the GUI. Detailed version with large screenshots: FEATURES.en.pdf."
        else
            t_title="Linux Mint Cinnamon post install script – Features"
            t_intro="Detailed description of every feature of <code>run.sh</code>: what it does and where the setting is found in the GUI, with a screenshot. Short version: FEATURES-OVERVIEW.en.pdf. Settings apply to the user account that runs the script."
        fi
        t_file="File:"
        t_on="Preselected"; t_off="Optional"; t_gui="GUI:"
        t_legend_on="already ticked in the selection menu"; t_legend_off="tick only if needed"
        t_features="features"; t_feature="feature"
        t_check="Default selection"
        t_check_intro="This is how the selection menu of <code>run.sh</code> is set up right now. What each feature does is described from page 2 on."
        t_check_on="preselected – runs unless you untick it"
        t_check_off="optional – tick it in the menu if needed"
        t_check_count="%s of %s preselected"
    fi

    cat <<EOF
<!DOCTYPE html>
<html lang="$lang">
<head>
<meta charset="utf-8">
<title>$t_title</title>
<link rel="stylesheet" href="overview.css">
</head>
<body class="$mode">
<header class="doc">
<img class="logo" src="mitmacherei-logo.png" alt="mitmacherei">
<h1>$t_title</h1>
<p>$t_intro</p>
EOF
    local version
    version=$(version_line "$lang")
    printf '<p class="meta">'
    [ -n "$version" ] && printf '<span class="version">%s</span>' "$(html_escape "$version")"
    [ -n "$version" ] && [ -n "$REPO_URL" ] && printf '<br>'
    [ -n "$REPO_URL" ] && printf '%s <a class="repo" href="%s">%s</a>' \
        "$([ "$lang" = "de" ] && echo "Quelle:" || echo "Source:")" "$REPO_URL" "$(html_escape "${REPO_URL#https://}")"
    printf '</p>\n</header>\n'

    local categories
    categories=$(printf '%s\n' "${FEATURE_CATEGORIES[@]}" | LC_ALL=C sort -u)

    # Page 1: default selection of all features
    printf '<section class="checklist">\n<h2>%s</h2>\n' "$t_check"
    printf '<p class="check-intro">%s</p>\n' "$t_check_intro"
    printf '<p class="check-legend"><span class="state on">✓</span>%s<span class="state off"></span>%s</p>\n' \
        "$t_check_on" "$t_check_off"
    printf '<div class="check-columns">\n'

    # Two columns, balanced by hand (CSS columns move whole groups to the next
    # page): biggest groups first, each into the shorter column.
    local -A col_of=()
    local left=0 right=0 n
    while IFS=' ' read -r n category; do
        if [ "$left" -le "$right" ]; then
            col_of[$category]=left; left=$((left + n + 3))
        else
            col_of[$category]=right; right=$((right + n + 3))
        fi
    done < <(printf '%s\n' "${FEATURE_CATEGORIES[@]}" | LC_ALL=C sort | uniq -c | sort -k1,1nr -k2 | awk '{print $1, $2}')

    local col
    for col in left right; do
        printf '<div class="check-col">\n'
        while IFS= read -r category; do
            [ "${col_of[$category]}" = "$col" ] || continue
            cat_title="$category"
            [ "$lang" = "de" ] && cat_title=$(category_de "$category")
            local n_on=0 n_all=0
            for ((i = 0; i < ${#FEATURE_IDS[@]}; i++)); do
                [ "${FEATURE_CATEGORIES[$i]}" = "$category" ] || continue
                n_all=$((n_all + 1))
                is_default_on "${FEATURE_DEFAULTS[$i]}" && n_on=$((n_on + 1))
            done
            # shellcheck disable=SC2059
            printf '<div class="check-group cat-%s">\n<h3>%s<span class="count">%s</span></h3>\n<ul>\n' \
                "$(to_anchor "$category")" "$(html_escape "$cat_title")" "$(printf "$t_check_count" "$n_on" "$n_all")"
            for ((i = 0; i < ${#FEATURE_IDS[@]}; i++)); do
                [ "${FEATURE_CATEGORIES[$i]}" = "$category" ] || continue
                if is_default_on "${FEATURE_DEFAULTS[$i]}"; then
                    printf '<li class="on"><span class="state on">✓</span><a href="#f-%s">%s</a></li>\n' \
                        "${FEATURE_IDS[$i]}" "$(html_title "$(feature_title "$i" "$lang")")"
                else
                    printf '<li class="off"><span class="state off"></span><a href="#f-%s">%s</a></li>\n' \
                        "${FEATURE_IDS[$i]}" "$(html_title "$(feature_title "$i" "$lang")")"
                fi
            done
            printf '</ul>\n</div>\n'
        done <<< "$categories"
        printf '</div>\n'
    done
    printf '</div>\n</section>\n'

    # Page 2 ff.: one card per feature
    printf '<div class="details">\n'
    printf '<div class="legend"><span class="item"><span class="badge on">%s</span>%s</span><span class="item"><span class="badge off">%s</span>%s</span></div>\n' \
        "$t_on" "$t_legend_on" "$t_off" "$t_legend_off"
    while IFS= read -r category; do
        cat_title="$category"
        [ "$lang" = "de" ] && cat_title=$(category_de "$category")
        count=0
        for ((i = 0; i < ${#FEATURE_IDS[@]}; i++)); do
            [ "${FEATURE_CATEGORIES[$i]}" = "$category" ] && count=$((count + 1))
        done
        printf '<section class="category cat-%s">\n' "$(to_anchor "$category")"
        printf '<h2>%s<span class="count">%s %s</span></h2>\n<div class="cards">\n' \
            "$(html_escape "$cat_title")" "$count" "$([ "$count" -eq 1 ] && echo "$t_feature" || echo "$t_features")"

        for ((i = 0; i < ${#FEATURE_IDS[@]}; i++)); do
            [ "${FEATURE_CATEGORIES[$i]}" = "$category" ] || continue
            if [ "$lang" = "de" ]; then
                doc="${FEATURE_DOCS_DE[$i]}"; gui="${FEATURE_GUIS_DE[$i]}"
            else
                doc="${FEATURE_DOCS_EN[$i]}"; gui="${FEATURE_GUIS_EN[$i]}"
            fi
            if is_default_on "${FEATURE_DEFAULTS[$i]}"; then on="on"; else on="off"; fi

            printf '<div class="card" id="f-%s">\n<div class="head">' "${FEATURE_IDS[$i]}"
            if [ "$on" = "on" ]; then
                printf '<span class="badge on">%s</span>' "$t_on"
            else
                printf '<span class="badge off">%s</span>' "$t_off"
            fi
            printf '<h3>%s</h3></div>\n' "$(html_title "$(feature_title "$i" "$lang")")"
            [ -n "$doc" ] && printf '<p class="what">%s</p>\n' "$(html_text "$doc")"
            [ -n "$gui" ] && printf '<p class="gui"><b>%s</b> %s</p>\n' "$t_gui" "$(html_gui "$gui")"
            if [ "$mode" = "long" ]; then
                file="${FEATURE_FILES[$i]##*/}"
                printf '<p class="file"><b>%s</b> <code>%s</code></p>\n' "$t_file" "$(html_escape "$file")"
            fi

            img="$DOCS_DIR/screenshots/$lang/${FEATURE_IDS[$i]}.png"
            if [ -f "$img" ]; then
                if [ "$mode" = "short" ]; then
                    # detail around the red frame
                    thumb="thumb-$lang-${FEATURE_IDS[$i]}.png"
                    make_thumb "$img" "$tmp/$thumb"
                else
                    # whole dialog
                    thumb="full-$lang-${FEATURE_IDS[$i]}.png"
                    "$IM_CONVERT" "$img" -strip "$tmp/$thumb"
                fi
                printf '<img class="shot" src="%s" alt="">\n' "$thumb"
            fi
            printf '</div>\n'
        done
        printf '</div>\n</section>\n'
    done <<< "$categories"

    printf '</div>\n</body>\n</html>\n'
}

build_pdfs() {
    local missing=() lang tmp pdf mode
    command -v weasyprint >/dev/null 2>&1 || missing+=(weasyprint)
    # ImageMagick 7 (magick) or 6 (convert/identify, e.g. Linux Mint 22)
    if command -v magick >/dev/null 2>&1; then
        IM_CONVERT=magick; IM_IDENTIFY="identify"
    elif command -v convert >/dev/null 2>&1; then
        IM_CONVERT=convert; IM_IDENTIFY="identify"
    else
        missing+=(imagemagick)
    fi
    if [ "${#missing[@]}" -gt 0 ]; then
        echo "Skipping PDFs: ${missing[*]} not installed (sudo apt-get install -y ${missing[*]})" >&2
        return 0
    fi

    load_version_info
    tmp=$(mktemp -d)
    cp "$DOCS_DIR/overview.css" "$DOCS_DIR/assets/mitmacherei-logo.png" "$tmp/"
    for mode in long short; do
        for lang in en de; do
            if [ "$mode" = "short" ]; then
                pdf="$DOCS_DIR/FEATURES-OVERVIEW.$lang.pdf"
            else
                pdf="$DOCS_DIR/FEATURES.$lang.pdf"
            fi
            render_pdf_html "$lang" "$tmp" "$mode" > "$tmp/$mode.$lang.html"
            if weasyprint "$tmp/$mode.$lang.html" "$pdf" 2> "$tmp/weasyprint.log"; then
                echo "Written: ${pdf#"$SCRIPT_DIR"/}"
            else
                echo "Error: WeasyPrint failed for ${pdf#"$SCRIPT_DIR"/}:" >&2
                cat "$tmp/weasyprint.log" >&2
                status=1
            fi
        done
    done
    rm -rf "$tmp"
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

if [ "$MODE" = "write" ] && [ "$PRINT" -eq 1 ]; then
    build_pdfs
fi

exit "$status"
