FEATURE_ID="settings_system-information_ignore-timeshift-no-setup-report"
FEATURE_NAME="System Information"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Ignore the timeshift-no-setup report"
FEATURE_DEFAULT="true"

run_feature() {
    dconf write /com/linuxmint/report/ignored-reports "@as ['timeshift-no-setup']"
}
