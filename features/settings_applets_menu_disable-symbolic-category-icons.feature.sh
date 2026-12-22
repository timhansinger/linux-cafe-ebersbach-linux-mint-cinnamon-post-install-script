FEATURE_ID="settings_applets_menu_disable-symbolic-category-icons"
FEATURE_NAME="Applets"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Menu - Disable symbolic icons for categories"
FEATURE_TITLE_EN="Menu: coloured category icons"
FEATURE_TITLE_DE="Menü: farbige Kategorie-Symbole"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="The categories in the start menu (Office, Internet, Graphics, …) are shown with colored icons instead of monochrome symbolic icons, which makes them easier to recognize."
FEATURE_DOC_DE="Die Kategorien im Startmenü (Büro, Internet, Grafik, …) werden mit farbigen Symbolen statt mit einfarbigen Sinnbild-Symbolen angezeigt, wodurch sie leichter zu erkennen sind."
FEATURE_GUI_EN="Right-click the Menu in the panel → Configure… → Appearance → Options → Use symbolic icons for categories (off)"
FEATURE_GUI_DE="Rechtsklick auf das Menü in der Leiste → Einrichten… → Erscheinungsbild → Optionen → Symbolische Symbole für Kategorien verwenden (aus)"
FEATURE_SHOT_CMD="xlet-settings applet menu@cinnamon.org"
FEATURE_SHOT_STEPS_EN="Appearance"
FEATURE_SHOT_STEPS_DE="Erscheinungsbild"
FEATURE_SHOT_TARGET_EN="Use symbolic icons for categories"
FEATURE_SHOT_TARGET_DE="Symbolische Symbole für Kategorien verwenden"

run_feature() {
    CONFIG_DIR="${HOME}/.config/cinnamon/spices/menu@cinnamon.org/"
    JSON=$(find "${CONFIG_DIR}" -maxdepth 1 -name "*.json" -type f | head -n1)
    jq '."symbolic-category-icons".value=false' $JSON | sponge "$JSON"
}
