FEATURE_ID="settings_touchpad_disable-when-mouse-connected"
FEATURE_NAME="Touchpad"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Disable touchpad when an external mouse is connected"
FEATURE_DEFAULT="false"

run_feature() {
    dconf write /org/cinnamon/desktop/peripherals/touchpad/send-events "'disabled-on-external-mouse'"
}
