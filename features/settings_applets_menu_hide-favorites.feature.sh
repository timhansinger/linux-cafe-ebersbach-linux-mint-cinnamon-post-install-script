FEATURE_ID="settings_applets_menu_hide-favorites"
FEATURE_NAME="Applets"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Menu - Hide Favorites"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Removes the 'Favorites' category from the start menu to keep the menu simple."
FEATURE_DOC_DE="Entfernt die Kategorie „Favoriten“ aus dem Startmenü, damit das Menü übersichtlich bleibt."
FEATURE_GUI_EN="Right-click the Menu in the panel → Configure… → Content → Content → Favorites (off)"
FEATURE_GUI_DE="Rechtsklick auf das Menü in der Leiste → Einrichten… → Inhalt → Inhalt → Favoriten (aus)"
FEATURE_SHOT_CMD="xlet-settings applet menu@cinnamon.org"
FEATURE_SHOT_STEPS_EN="Content"
FEATURE_SHOT_STEPS_DE="Inhalt"
FEATURE_SHOT_TARGET_EN="Favorites"
FEATURE_SHOT_TARGET_DE="Favoriten"

run_feature() {
    CONFIG_DIR="${HOME}/.config/cinnamon/spices/menu@cinnamon.org/"
    JSON=$(find "${CONFIG_DIR}" -maxdepth 1 -name "*.json" -type f | head -n1)
    jq '."show-favorites".value=false' $JSON | sponge "$JSON"
}
