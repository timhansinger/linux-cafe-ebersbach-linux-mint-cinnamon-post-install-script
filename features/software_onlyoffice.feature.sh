FEATURE_ID="software_onlyoffice"
FEATURE_NAME="OnlyOffice"
FEATURE_CATEGORY="Software"
FEATURE_DESC="Install OnlyOffice package via flatpak"
FEATURE_TITLE_EN="Install ONLYOFFICE"
FEATURE_TITLE_DE="ONLYOFFICE installieren"
FEATURE_DEFAULT="false"
FEATURE_DOC_EN="Installs ONLYOFFICE Desktop Editors from Flathub, an office suite whose look and file compatibility are close to Microsoft Office."
FEATURE_DOC_DE="Installiert ONLYOFFICE Desktop Editors von Flathub, ein Büroprogramm, das in Aussehen und Dateikompatibilität Microsoft Office sehr nahe kommt."

run_feature() {
    local remote="flathub"
    local application="org.onlyoffice.desktopeditors"
    sudo flatpak install -y "$remote" "$application"
}
