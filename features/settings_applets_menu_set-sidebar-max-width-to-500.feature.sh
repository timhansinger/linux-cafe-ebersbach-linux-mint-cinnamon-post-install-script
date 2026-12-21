FEATURE_ID="settings_applets_menu_set-sidebar-max-width-to-500"
FEATURE_NAME="Applets"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Menu - Set maximum sidebar width to 500"
FEATURE_TITLE_EN="Menu: sidebar max. 500 px wide"
FEATURE_TITLE_DE="Menü: Seitenleiste max. 500 px breit"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Sets the maximum width of the start menu sidebar to 500 pixels, so long entries are not cut off."
FEATURE_DOC_DE="Setzt die maximale Breite der Seitenleiste im Startmenü auf 500 Pixel, damit lange Einträge nicht abgeschnitten werden."
FEATURE_GUI_EN="Right-click the Menu in the panel → Configure… → Appearance → Options → Maximum sidebar width (px)"
FEATURE_GUI_DE="Rechtsklick auf das Menü in der Leiste → Einrichten… → Erscheinungsbild → Optionen → Maximale Seitenleistenbreite (px)"
FEATURE_SHOT_CMD="xlet-settings applet menu@cinnamon.org"
FEATURE_SHOT_STEPS_EN="Appearance"
FEATURE_SHOT_STEPS_DE="Erscheinungsbild"
FEATURE_SHOT_TARGET_EN="Maximum sidebar width (px)"
FEATURE_SHOT_TARGET_DE="Maximale Seitenleistenbreite (px)"

run_feature() {
    CONFIG_DIR="${HOME}/.config/cinnamon/spices/menu@cinnamon.org/"
    JSON=$(find "${CONFIG_DIR}" -maxdepth 1 -name "*.json" -type f | head -n1)
    jq '."sidebar-max-width".value=500' $JSON | sponge "$JSON"
}
