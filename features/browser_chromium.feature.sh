FEATURE_ID="browser_chromium"
FEATURE_NAME="Chromium"
FEATURE_CATEGORY="Browser"
FEATURE_DESC="Install Chromium package via apt"
FEATURE_TITLE_EN="Install Chromium"
FEATURE_TITLE_DE="Chromium installieren"
FEATURE_DEFAULT="false"
FEATURE_DOC_EN="Installs Chromium, the open source browser that Google Chrome is based on, from the Linux Mint package sources."
FEATURE_DOC_DE="Installiert Chromium, den Open-Source-Browser, auf dem Google Chrome basiert, aus den Paketquellen von Linux Mint."

run_feature() {
    sudo apt-get install -y chromium
}
