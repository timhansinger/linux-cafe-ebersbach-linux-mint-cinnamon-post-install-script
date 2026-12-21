FEATURE_ID="settings_nemo_image-converter-and-additional-tools"
FEATURE_NAME="Nemo"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Install and activate Nemo Image Converter and additional tools"
FEATURE_TITLE_EN="Nemo: image converter and extra tools"
FEATURE_TITLE_DE="Nemo: Bildkonverter und Zusatzwerkzeuge"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Installs file manager extras for images: nemo-image-converter (right-click on images → resize or rotate) and the 'Convert Image Format' Nemo action from Cinnamon Spices (convert images between formats like JPG, PNG, WebP, HEIC, PDF) with its helper programs. Both are enabled in Nemo afterwards. Optionally (off by default, NEMO_INSTALL_SIMPLYCONVERTFILE) SimplyConvertFile can be installed as well."
FEATURE_DOC_DE="Installiert Bild-Zusatzfunktionen für die Dateiverwaltung: nemo-image-converter (Rechtsklick auf Bilder → Größe ändern oder drehen) und die Nemo-Aktion „Convert Image Format“ von Cinnamon Spices (Bilder zwischen Formaten wie JPG, PNG, WebP, HEIC, PDF umwandeln) samt Hilfsprogrammen. Beides wird anschließend in Nemo aktiviert. Optional (standardmäßig aus, NEMO_INSTALL_SIMPLYCONVERTFILE) kann zusätzlich SimplyConvertFile installiert werden."
FEATURE_GUI_EN="Files (Nemo) → Edit → Plugins (enable/disable extensions and actions)"
FEATURE_GUI_DE="Dateien (Nemo) → Bearbeiten → Plugins (Erweiterungen und Aktionen ein-/ausschalten)"

# Set to "false" to skip SimplyConvertFile (third-party apt repo, app,
# its dependencies and the Nemo action)
NEMO_INSTALL_SIMPLYCONVERTFILE="false"

run_feature() {
    # nemo-image-converter (Nemo extension: resize/rotate images)
    local -a nemo_image_converter_pkgs=(
        nemo-image-converter
    )

    # SimplyConvertFile (app + recommended dependencies)
    # https://thigschuch.github.io/SimplyConvertFile/getting-started/dependencies
    # Not included: libreoffice (preinstalled on Mint), calibre (large)
    local -a simplyconvertfile_pkgs=(
        simplyconvertfile
        imagemagick ffmpeg pandoc poppler-utils
        p7zip-full rar genisoimage rpm2cpio cpio lzop xz-utils
    )

    # Convert Image Format action (core + optional dependencies)
    # https://cinnamon-spices.linuxmint.com/actions/view/42
    # xenity comes from the Linux Mint "backport" repository component
    local -a convert_image_format_pkgs=(
        xenity libnotify-bin imagemagick poppler-utils img2pdf file findutils coreutils gzip
        libjxl-tools libavif-bin libheif-examples libheif1 libopenjp2-7 librsvg2-bin
        inkscape potrace ghostscript libavif-gdk-pixbuf heif-gdk-pixbuf
    )

    # Download and unpack a Nemo action from Cinnamon Spices (skipped if present)
    install_nemo_action() {
        local uuid="$1"
        local actions_dir="$HOME/.local/share/nemo/actions"
        local zip_url="https://cinnamon-spices.linuxmint.com/files/actions/${uuid}.zip"
        local tmp_zip

        if [ -d "$actions_dir/$uuid" ]; then
            echo "[SKIP] Nemo action already installed: $uuid"
            return 0
        fi

        mkdir -p "$actions_dir"
        tmp_zip=$(mktemp --suffix=".zip")
        if ! wget -q -O "$tmp_zip" "$zip_url" || ! unzip -o -q "$tmp_zip" -d "$actions_dir"; then
            rm -f "$tmp_zip"
            echo "Error: could not install Nemo action $uuid" >&2
            return 1
        fi
        rm -f "$tmp_zip"
    }

    # Remove only the given entries from a dconf string list, keep all others
    remove_from_dconf_list() {
        local key="$1"
        shift
        local value item
        value=$(dconf read "$key")
        value="${value#@as }"
        for item in "$@"; do
            value="${value//"'$item', "/}"
            value="${value//", '$item'"/}"
            value="${value//"'$item'"/}"
        done
        if [ -z "$value" ] || [ "$value" = "[]" ]; then
            value="@as []"
        fi
        dconf write "$key" "$value"
    }

    local -a packages=(
        "${nemo_image_converter_pkgs[@]}"
        "${convert_image_format_pkgs[@]}"
    )
    local -a actions=(
        "convert-image-format@el-amine-404"
    )

    if [ "$NEMO_INSTALL_SIMPLYCONVERTFILE" = "true" ]; then
        # SimplyConvertFile apt repository (safe to run again)
        curl -fsSL https://thigschuch.github.io/SimplyConvertFile/gpg.key \
            | sudo gpg --dearmor --yes -o /usr/share/keyrings/simplyconvertfile.gpg || return 1
        echo "deb [signed-by=/usr/share/keyrings/simplyconvertfile.gpg] https://thigschuch.github.io/SimplyConvertFile/ stable main" \
            | sudo tee /etc/apt/sources.list.d/simplyconvertfile.list >/dev/null || return 1

        packages+=("${simplyconvertfile_pkgs[@]}")
        actions+=("simplyconvertfile@thigschuch")
    fi

    sudo apt-get update || return 1
    sudo apt-get install -y "${packages[@]}" || return 1

    local action
    for action in "${actions[@]}"; do
        install_nemo_action "$action" || return 1
    done

    # Enable the extension and actions in case they were disabled
    remove_from_dconf_list /org/nemo/plugins/disabled-extensions NemoImageConverter
    remove_from_dconf_list /org/nemo/plugins/disabled-actions "${actions[@]/%/.nemo_action}"
}
