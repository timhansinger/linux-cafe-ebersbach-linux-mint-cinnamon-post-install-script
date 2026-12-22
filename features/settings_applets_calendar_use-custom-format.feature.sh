FEATURE_ID="settings_applets_calendar_use-custom-format"
FEATURE_NAME="Applets"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Calendar - Use custom format"
FEATURE_TITLE_EN="Clock: show weekday and date"
FEATURE_TITLE_DE="Uhr: Wochentag und Datum anzeigen"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Changes the clock in the panel to show the weekday and date together with the time, using the format %a, %b %e, %H:%M (e.g. 'Mon, Jan 1, 10:00'; names follow the system language)."
FEATURE_DOC_DE="Ändert die Uhr in der Leiste so, dass neben der Uhrzeit auch Wochentag und Datum angezeigt werden, im Format %a, %b %e, %H:%M (z. B. „Mo, Jan 1, 10:00“; die Namen richten sich nach der Systemsprache)."
FEATURE_GUI_EN="Right-click the clock in the panel → Configure… → Display → Use a custom date format / Date format"
FEATURE_GUI_DE="Rechtsklick auf die Uhr in der Leiste → Einrichten… → Bildschirm → Ein eigenes Datumsformat verwenden / Datumsformat"
FEATURE_SHOT_CMD="xlet-settings applet calendar@cinnamon.org"
FEATURE_SHOT_TARGET_EN="Use a custom date format|Date format"
FEATURE_SHOT_TARGET_DE="Ein eigenes Datumsformat verwenden|Datumsformat"

run_feature() {
    CONFIG_DIR="${HOME}/.config/cinnamon/spices/calendar@cinnamon.org/"
    JSON=$(find "${CONFIG_DIR}" -maxdepth 1 -name "*.json" -type f | head -n1)
    jq '."custom-format".value="%a, %b %e, %H:%M"' $JSON | sponge "$JSON" # Mon, Jan 1, 10:00
    jq '."use-custom-format".value=true' $JSON | sponge "$JSON"
}
