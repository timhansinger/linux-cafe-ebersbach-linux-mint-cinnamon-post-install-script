FEATURE_ID="settings_applets_menu_hide-desktop-favorites-home-recents"
FEATURE_NAME="Applets"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Menu - Hide Desktop, Favorites, Home and Recents"
FEATURE_TITLE_EN="Menu: hide Desktop, Favorites, Home, Recents"
FEATURE_TITLE_DE="Menü: Favoriten, Kürzliche u. a. ausblenden"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Removes the 'Favorites' and 'Recents' (recently opened files) categories and the 'Desktop' and 'Home' (home folder) entries from the places in the start menu sidebar to keep the menu simple."
FEATURE_DOC_DE="Entfernt die Kategorien „Favoriten“ und „Kürzliche“ (zuletzt geöffnete Dateien) sowie die Einträge „Schreibtisch“ und „Persönlicher Ordner“ aus den Orten in der Seitenleiste des Startmenüs, damit das Menü übersichtlich bleibt."
FEATURE_GUI_EN="Right-click the Menu in the panel → Configure… → Content → Content: Favorites, Recents (off); Places: Desktop, Home (off)"
FEATURE_GUI_DE="Rechtsklick auf das Menü in der Leiste → Einrichten… → Inhalt → Inhalt: Favoriten, Kürzliche (aus); Orte: Schreibtisch, Persönlicher Ordner (aus)"
FEATURE_SHOT_CMD="xlet-settings applet menu@cinnamon.org"
FEATURE_SHOT_STEPS_EN="Content"
FEATURE_SHOT_STEPS_DE="Inhalt"
FEATURE_SHOT_TARGET_EN="Favorites|Recents|Desktop|Home"
FEATURE_SHOT_TARGET_DE="Favoriten|Kürzliche|Schreibtisch|Persönlicher Ordner"

run_feature() {
    CONFIG_DIR="${HOME}/.config/cinnamon/spices/menu@cinnamon.org/"
    JSON=$(find "${CONFIG_DIR}" -maxdepth 1 -name "*.json" -type f | head -n1)
    jq '."show-desktop".value=false | ."show-favorites".value=false | ."show-home".value=false | ."show-recents".value=false' "$JSON" | sponge "$JSON"
}
