FEATURE_ID="settings_update-manager_show-size-column"
FEATURE_NAME="Update Manager"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Show Size Column"
FEATURE_TITLE_EN="Updates: show size column"
FEATURE_TITLE_DE="Aktualisierungen: Spalte „Größe“ anzeigen"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Shows an additional column with the download size of each update in the Update Manager."
FEATURE_DOC_DE="Zeigt in der Aktualisierungsverwaltung eine zusätzliche Spalte mit der Downloadgröße jeder Aktualisierung an."
FEATURE_GUI_EN="Update Manager → View → Visible Columns → Size"
FEATURE_GUI_DE="Aktualisierungsverwaltung → Ansicht → Sichtbare Spalten → Größe"
FEATURE_SHOT_CMD="mintupdate"
FEATURE_SHOT_PRE="pkill -f mintUpdate/mintUpdate.py"
FEATURE_SHOT_STEPS_EN="View|Visible Columns"
FEATURE_SHOT_STEPS_DE="Ansicht|Sichtbare Spalten"
FEATURE_SHOT_TARGET_EN="Size"
FEATURE_SHOT_TARGET_DE="Größe"

run_feature() {
    dconf write /com/linuxmint/updates/show-size-column true
}
