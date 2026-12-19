FEATURE_ID="settings_bluetooth_turn-off"
FEATURE_NAME="Bluetooth"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Turn Bluetooth off"
FEATURE_DEFAULT="true"

run_feature() {
    sudo rfkill block bluetooth
}
