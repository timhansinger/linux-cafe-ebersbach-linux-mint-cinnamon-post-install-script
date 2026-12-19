FEATURE_ID="settings_update-manager_hide-tray-icon"
FEATURE_NAME="Update Manager"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Hide the tray icon if no updates are available"
FEATURE_DEFAULT="true"

run_feature() {
    dconf write /com/linuxmint/updates/hide-systray true
}
