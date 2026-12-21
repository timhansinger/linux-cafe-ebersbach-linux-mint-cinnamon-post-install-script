FEATURE_ID="settings_applets_printers_show-printer-icon-when-printing"
FEATURE_NAME="Applets"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Printers - Show printer icon when printing"
FEATURE_TITLE_EN="Panel: printer icon only while printing"
FEATURE_TITLE_DE="Leiste: Druckersymbol nur beim Drucken"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="The printer icon in the panel only appears while something is being printed, instead of always being visible when a printer is set up."
FEATURE_DOC_DE="Das Druckersymbol in der Leiste erscheint nur, während etwas gedruckt wird, statt immer sichtbar zu sein, sobald ein Drucker eingerichtet ist."
FEATURE_GUI_EN="System Settings → Applets → Printers → Configure → Show printer icon → When printing"
FEATURE_GUI_DE="Systemeinstellungen → Applets → Drucker → Einrichten → Druckersymbol anzeigen → Beim Drucken"
FEATURE_SHOT_CMD="xlet-settings applet printers@cinnamon.org"
FEATURE_SHOT_TARGET_EN="Show printer icon"
FEATURE_SHOT_TARGET_DE="Druckersymbol anzeigen"

run_feature() {
    CONFIG_DIR="${HOME}/.config/cinnamon/spices/printers@cinnamon.org/"
    JSON=$(find "${CONFIG_DIR}" -maxdepth 1 -name "*.json" -type f | head -n1)
    jq '."show-icon".value="jobs"' $JSON | sponge "$JSON"
}
