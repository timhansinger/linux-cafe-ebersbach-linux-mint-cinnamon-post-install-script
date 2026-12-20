FEATURE_ID="settings_update-manager_show-size-column"
FEATURE_NAME="Update Manager"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Show Size Column"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Shows an additional column with the download size of each update in the Update Manager."
FEATURE_DOC_DE="Zeigt in der Aktualisierungsverwaltung eine zusätzliche Spalte mit der Downloadgröße jeder Aktualisierung an."
FEATURE_GUI_EN="Update Manager → View → Visible Columns → Size"
FEATURE_GUI_DE="Aktualisierungsverwaltung → Ansicht → Sichtbare Spalten → Größe"

run_feature() {
    dconf write /com/linuxmint/updates/show-size-column true
}
