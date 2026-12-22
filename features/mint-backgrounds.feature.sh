FEATURE_ID="mint-backgrounds"
FEATURE_NAME="Mint Backgrounds"
FEATURE_CATEGORY="Wallpaper"
FEATURE_DESC="Install Mint Backgrounds via apt"
FEATURE_TITLE_EN="Install all Linux Mint wallpapers"
FEATURE_TITLE_DE="Alle Linux-Mint-Hintergrundbilder installieren"
FEATURE_DEFAULT="false"
FEATURE_DOC_EN="Installs the wallpaper collections of all Linux Mint releases (all mint-backgrounds-* packages). They can then be selected as desktop background."
FEATURE_DOC_DE="Installiert die Hintergrundbild-Sammlungen aller Linux-Mint-Versionen (alle mint-backgrounds-*-Pakete). Sie können danach als Schreibtischhintergrund ausgewählt werden."
FEATURE_GUI_EN="System Settings → Backgrounds"
FEATURE_GUI_DE="Systemeinstellungen → Hintergrundbilder"

run_feature() {
    sudo apt-get install -y mint-backgrounds-*
}
