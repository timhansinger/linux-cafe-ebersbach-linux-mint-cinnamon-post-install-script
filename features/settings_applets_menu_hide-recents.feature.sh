FEATURE_ID="settings_applets_menu_hide-recents"
FEATURE_NAME="Applets"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Menu - Hide Recents"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Removes the 'Recents' category (recently opened files) from the start menu to keep the menu simple."
FEATURE_DOC_DE="Entfernt die Kategorie „Kürzliche“ (zuletzt geöffnete Dateien) aus dem Startmenü, damit das Menü übersichtlich bleibt."
FEATURE_GUI_EN="Right-click the Menu in the panel → Configure… → Content → Content → Recents (off)"
FEATURE_GUI_DE="Rechtsklick auf das Menü in der Leiste → Einrichten… → Inhalt → Inhalt → Kürzliche (aus)"
FEATURE_SHOT_CMD="xlet-settings applet menu@cinnamon.org"
FEATURE_SHOT_STEPS_EN="Content"
FEATURE_SHOT_STEPS_DE="Inhalt"
FEATURE_SHOT_TARGET_EN="Recents"
FEATURE_SHOT_TARGET_DE="Kürzliche"

run_feature() {
    CONFIG_DIR="${HOME}/.config/cinnamon/spices/menu@cinnamon.org/"
    JSON=$(find "${CONFIG_DIR}" -maxdepth 1 -name "*.json" -type f | head -n1)
    jq '."show-recents".value=false' $JSON | sponge "$JSON"
}
