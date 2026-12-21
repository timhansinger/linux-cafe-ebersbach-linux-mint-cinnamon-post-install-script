FEATURE_ID="settings_bluetooth_turn-off"
FEATURE_NAME="Bluetooth"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Turn Bluetooth off"
FEATURE_TITLE_EN="Bluetooth: turn off"
FEATURE_TITLE_DE="Bluetooth: ausschalten"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Switches Bluetooth off (rfkill block). This saves energy and avoids unwanted connections; it can be switched on again at any time."
FEATURE_DOC_DE="Schaltet Bluetooth aus (rfkill block). Das spart Energie und verhindert ungewollte Verbindungen; es kann jederzeit wieder eingeschaltet werden."
FEATURE_GUI_EN="Bluetooth icon in the panel → Turn Bluetooth off (or the Bluetooth Manager)"
FEATURE_GUI_DE="Bluetooth-Symbol in der Leiste → Bluetooth ausschalten (oder die Bluetooth-Verwaltung)"

run_feature() {
    sudo rfkill block bluetooth
}
