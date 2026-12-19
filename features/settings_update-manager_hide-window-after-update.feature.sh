FEATURE_ID="settings_update-manager_hide-window-after-update"
FEATURE_NAME="Update Manager"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Hide the update manager after applying updates"
FEATURE_DEFAULT="true"

run_feature() {
    dconf write /com/linuxmint/updates/hide-window-after-update true
}
