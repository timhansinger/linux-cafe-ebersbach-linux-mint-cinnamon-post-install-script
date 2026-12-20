FEATURE_ID="settings_update-manager_hide-tray-icon"
FEATURE_NAME="Update Manager"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Hide the tray icon if no updates are available"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="The Update Manager icon in the panel only appears when updates are available (or in case of errors), instead of always being visible."
FEATURE_DOC_DE="Das Symbol der Aktualisierungsverwaltung in der Leiste erscheint nur, wenn Aktualisierungen verfügbar sind (oder bei Fehlern), statt immer sichtbar zu sein."
FEATURE_GUI_EN="Update Manager → Edit → Preferences → Options → Interface → Only show a tray icon when updates are available or in case of errors"
FEATURE_GUI_DE="Aktualisierungsverwaltung → Bearbeiten → Einstellungen → Optionen → Oberfläche → Das Systemleistensymbol nur anzeigen, wenn Aktualisierungen verfügbar sind oder im Falle eines Fehlers"

run_feature() {
    dconf write /com/linuxmint/updates/hide-systray true
}
