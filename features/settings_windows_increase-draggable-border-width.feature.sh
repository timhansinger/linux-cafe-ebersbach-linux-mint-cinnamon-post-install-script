FEATURE_ID="settings_windows_increase-draggable-border-width"
FEATURE_NAME="Windows"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Increase draggable border width"
FEATURE_TITLE_EN="Windows: wider border for resizing"
FEATURE_TITLE_DE="Fenster: breiterer Rand zum Größe ändern"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Makes the invisible border around windows wider (13 pixels), so it is easier to grab the window edge with the mouse to resize it."
FEATURE_DOC_DE="Macht den unsichtbaren Rand um Fenster breiter (13 Pixel), damit man den Fensterrand zum Ändern der Größe leichter mit der Maus greifen kann."
FEATURE_GUI_EN="System Settings → Windows → Behavior → Moving and Resizing Windows → Draggable border width"
FEATURE_GUI_DE="Systemeinstellungen → Fenster → Verhalten → Fenster bewegen und Größe ändern → Breite der ziehbaren Ränder"
FEATURE_SHOT_CMD="cinnamon-settings windows"
FEATURE_SHOT_STEPS_EN="Behavior"
FEATURE_SHOT_STEPS_DE="Verhalten"
FEATURE_SHOT_TARGET_EN="Draggable border width"
FEATURE_SHOT_TARGET_DE="Breite der ziehbaren Ränder"

run_feature() {
    local border_width=13
    dconf write /org/cinnamon/muffin/draggable-border-width $border_width
}
