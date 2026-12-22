FEATURE_ID="desktop-shortcuts"
FEATURE_NAME="Desktop shortcuts"
FEATURE_CATEGORY="Support"
FEATURE_DESC="Create desktop shortcuts"
FEATURE_TITLE_EN="Create help shortcuts on the desktop"
FEATURE_TITLE_DE="Hilfe-Verknüpfungen auf dem Schreibtisch anlegen"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Copies help material to the desktop: the folder 'Erste Hilfe' with PDF guides (LibreOffice, Linux Mint system topics) and the folder 'Hilfe bei Fragen' with links to the Linux Café Ebersbach, the LinuxGuides community, the German Linux Mint forum and the ubuntuusers forum. Existing files with the same name are overwritten."
FEATURE_DOC_DE="Kopiert Hilfematerial auf den Schreibtisch: den Ordner „Erste Hilfe“ mit PDF-Anleitungen (LibreOffice, Themen rund um Linux Mint) und den Ordner „Hilfe bei Fragen“ mit Links zum Linux Café Ebersbach, zur LinuxGuides-Community, zum deutschen Linux-Mint-Forum und zum ubuntuusers-Forum. Gleichnamige vorhandene Dateien werden überschrieben."

run_feature() {
    local feature_dir desktop_dir
    feature_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

    desktop_dir=$(xdg-user-dir DESKTOP 2>/dev/null)
    # xdg-user-dir returns $HOME when DESKTOP is unset -> fall back to ~/Desktop
    if [ -z "$desktop_dir" ] || [ "$desktop_dir" = "$HOME" ]; then
        desktop_dir="$HOME/Desktop"
    fi

    mkdir -p "$desktop_dir"
    cp -rf "$feature_dir/desktop/." "$desktop_dir/"
}
