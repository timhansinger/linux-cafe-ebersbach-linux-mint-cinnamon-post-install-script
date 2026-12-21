FEATURE_ID="settings_nemo_hide-mounted-drives-on-desktop"
FEATURE_NAME="Nemo"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Hide mounted drives on desktop"
FEATURE_TITLE_EN="Desktop: hide mounted drives"
FEATURE_TITLE_DE="Schreibtisch: Laufwerke nicht anzeigen"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Mounted drives (USB sticks, external hard drives, other partitions) are no longer shown as icons on the desktop. They are still available in the file manager."
FEATURE_DOC_DE="Eingehängte Laufwerke (USB-Sticks, externe Festplatten, andere Partitionen) werden nicht mehr als Symbole auf dem Schreibtisch angezeigt. In der Dateiverwaltung sind sie weiterhin erreichbar."
FEATURE_GUI_EN="System Settings → Desktop → Desktop Icons → Mounted Drives (off)"
FEATURE_GUI_DE="Systemeinstellungen → Schreibtisch → Schreibtischsymbole → Eingehängte Geräte (aus)"
FEATURE_SHOT_CMD="cinnamon-settings desktop"
FEATURE_SHOT_TARGET_EN="Mounted Drives"
FEATURE_SHOT_TARGET_DE="Eingehängte Geräte"

run_feature() {
    dconf write /org/nemo/desktop/volumes-visible false
}
