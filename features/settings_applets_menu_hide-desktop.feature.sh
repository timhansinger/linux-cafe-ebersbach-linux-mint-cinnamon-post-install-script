FEATURE_ID="settings_applets_menu_hide-desktop"
FEATURE_NAME="Applets"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Menu - Hide Desktop"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Removes the 'Desktop' entry from the places in the start menu sidebar to keep the menu simple."
FEATURE_DOC_DE="Entfernt den Eintrag „Schreibtisch“ aus den Orten in der Seitenleiste des Startmenüs, damit das Menü übersichtlich bleibt."
FEATURE_GUI_EN="Right-click the Menu in the panel → Configure… → Content → Places → Desktop (off)"
FEATURE_GUI_DE="Rechtsklick auf das Menü in der Leiste → Einrichten… → Inhalt → Orte → Schreibtisch (aus)"
FEATURE_SHOT_CMD="xlet-settings applet menu@cinnamon.org"
FEATURE_SHOT_STEPS_EN="Content"
FEATURE_SHOT_STEPS_DE="Inhalt"
FEATURE_SHOT_TARGET_EN="Desktop"
FEATURE_SHOT_TARGET_DE="Schreibtisch"

run_feature() {
    CONFIG_DIR="${HOME}/.config/cinnamon/spices/menu@cinnamon.org/"
    JSON=$(find "${CONFIG_DIR}" -maxdepth 1 -name "*.json" -type f | head -n1)
    jq '."show-desktop".value=false' $JSON | sponge "$JSON"
}
