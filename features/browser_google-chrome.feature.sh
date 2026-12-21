FEATURE_ID="browser_google-chrome"
FEATURE_NAME="Google Chrome"
FEATURE_CATEGORY="Browser"
FEATURE_DESC="Install Google Chrome via official .deb"
FEATURE_TITLE_EN="Install Google Chrome"
FEATURE_TITLE_DE="Google Chrome installieren"
FEATURE_DEFAULT="false"
FEATURE_DOC_EN="Downloads the official Google Chrome .deb package from google.com and installs it. This also registers Google's package repository, so Chrome receives updates through the Update Manager."
FEATURE_DOC_DE="Lädt das offizielle .deb-Paket von Google Chrome von google.com herunter und installiert es. Dabei wird auch die Paketquelle von Google eingetragen, sodass Chrome über die Aktualisierungsverwaltung Updates erhält."

run_feature() {
    # google-chrome-stable is not in the Ubuntu/Mint repos. Installing Google's
    # .deb also registers Google's apt repository, so Chrome gets regular updates.
    local deb
    deb="$(mktemp --suffix=.deb)" || return 1
    if wget -qO "$deb" https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb \
        && chmod 644 "$deb" \
        && sudo apt-get install -y "$deb"; then
        rm -f "$deb"
    else
        rm -f "$deb"
        return 1
    fi
}
