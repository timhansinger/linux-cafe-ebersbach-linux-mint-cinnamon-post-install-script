FEATURE_ID="browser_google-chrome"
FEATURE_NAME="Google Chrome"
FEATURE_CATEGORY="Browser"
FEATURE_DESC="Install Google Chrome via official .deb (adds Google apt repo for updates)"
FEATURE_DEFAULT="false"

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
