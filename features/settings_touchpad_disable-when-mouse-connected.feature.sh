FEATURE_ID="settings_touchpad_disable-when-mouse-connected"
FEATURE_NAME="Touchpad"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Disable touchpad when an external mouse is connected"
FEATURE_DEFAULT="false"
FEATURE_DOC_EN="Turns the laptop touchpad off automatically while an external mouse is connected, so the cursor does not jump when touching the touchpad by accident while typing."
FEATURE_DOC_DE="Schaltet das Touchpad des Laptops automatisch ab, solange eine externe Maus angeschlossen ist, damit der Mauszeiger beim versehentlichen Berühren während des Tippens nicht springt."
FEATURE_GUI_EN="System Settings → Mouse and Touchpad → Touchpad → Touchpad is → Disabled when a mouse is attached"
FEATURE_GUI_DE="Systemeinstellungen → Maus und Touchpad → Touchpad → Touchpad ist → Deaktiviert, wenn eine Maus angeschlossen ist"
FEATURE_SHOT_CMD="cinnamon-settings mouse"
FEATURE_SHOT_STEPS_EN="Touchpad"
FEATURE_SHOT_STEPS_DE="Touchpad"
FEATURE_SHOT_TARGET_EN="Touchpad is"
FEATURE_SHOT_TARGET_DE="Touchpad ist"

run_feature() {
    dconf write /org/cinnamon/desktop/peripherals/touchpad/send-events "'disabled-on-external-mouse'"
}
