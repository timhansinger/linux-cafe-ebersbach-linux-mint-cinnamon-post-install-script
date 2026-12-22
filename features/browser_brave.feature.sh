FEATURE_ID="browser_brave"
FEATURE_NAME="Brave Browser"
FEATURE_CATEGORY="Browser"
FEATURE_DESC="Install Brave Browser package via script"
FEATURE_TITLE_EN="Install Brave Browser"
FEATURE_TITLE_DE="Brave Browser installieren"
FEATURE_DEFAULT="false"
FEATURE_DOC_EN="Installs the Brave web browser with the official install script from brave.com. The script also adds Brave's package repository, so Brave is updated together with the normal system updates."
FEATURE_DOC_DE="Installiert den Webbrowser Brave mit dem offiziellen Installationsskript von brave.com. Dabei wird auch die Paketquelle von Brave eingerichtet, sodass Brave zusammen mit den normalen Systemaktualisierungen aktualisiert wird."

run_feature() {
    curl -fsS https://dl.brave.com/install.sh | sh
}
