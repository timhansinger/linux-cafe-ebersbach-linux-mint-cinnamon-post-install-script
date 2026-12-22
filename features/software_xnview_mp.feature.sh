FEATURE_ID="software_xnview_mp"
FEATURE_NAME="XnView MP"
FEATURE_CATEGORY="Software"
FEATURE_DESC="Install XnView MP via flatpak"
FEATURE_TITLE_EN="Install XnView MP (image viewer)"
FEATURE_TITLE_DE="XnView MP installieren (Bildbetrachter)"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Installs XnView MP from Flathub, an image viewer and organizer that can also convert and batch-edit images (free for private use)."
FEATURE_DOC_DE="Installiert XnView MP von Flathub, ein Bildbetrachter und -verwaltungsprogramm, das Bilder auch umwandeln und stapelweise bearbeiten kann (für private Nutzung kostenlos)."

run_feature() {
    local remote="flathub"
    local application="com.xnview.XnViewMP"
    sudo flatpak install -y "$remote" "$application"
}
