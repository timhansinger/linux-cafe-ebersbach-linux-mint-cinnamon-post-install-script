FEATURE_ID="settings_applets_menu_hide-home"
FEATURE_NAME="Applets"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Menu - Hide Home"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Removes the 'Home' (home folder) entry from the places in the start menu sidebar to keep the menu simple."
FEATURE_DOC_DE="Entfernt den Eintrag „Persönlicher Ordner“ aus den Orten in der Seitenleiste des Startmenüs, damit das Menü übersichtlich bleibt."
FEATURE_GUI_EN="Right-click the Menu in the panel → Configure… → Content → Places → Home (off)"
FEATURE_GUI_DE="Rechtsklick auf das Menü in der Leiste → Einrichten… → Inhalt → Orte → Persönlicher Ordner (aus)"
FEATURE_SHOT_CMD="xlet-settings applet menu@cinnamon.org"
FEATURE_SHOT_STEPS_EN="Content"
FEATURE_SHOT_STEPS_DE="Inhalt"
FEATURE_SHOT_TARGET_EN="Home"
FEATURE_SHOT_TARGET_DE="Persönlicher Ordner"

run_feature() {
    CONFIG_DIR="${HOME}/.config/cinnamon/spices/menu@cinnamon.org/"
    JSON=$(find "${CONFIG_DIR}" -maxdepth 1 -name "*.json" -type f | head -n1)
    jq '."show-home".value=false' $JSON | sponge "$JSON"
}
