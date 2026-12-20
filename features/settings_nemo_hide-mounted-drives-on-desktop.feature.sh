FEATURE_ID="settings_nemo_hide-mounted-drives-on-desktop"
FEATURE_NAME="Nemo"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Hide mounted drives on desktop"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Mounted drives (USB sticks, external hard drives, other partitions) are no longer shown as icons on the desktop. They are still available in the file manager."
FEATURE_DOC_DE="Eingehängte Laufwerke (USB-Sticks, externe Festplatten, andere Partitionen) werden nicht mehr als Symbole auf dem Schreibtisch angezeigt. In der Dateiverwaltung sind sie weiterhin erreichbar."
FEATURE_GUI_EN="System Settings → Desktop → Desktop Icons → Mounted Drives (off)"
FEATURE_GUI_DE="Systemeinstellungen → Schreibtisch → Schreibtischsymbole → Eingehängte Geräte (aus)"

run_feature() {
    dconf write /org/nemo/desktop/volumes-visible false
}
