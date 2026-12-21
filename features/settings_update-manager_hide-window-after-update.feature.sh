FEATURE_ID="settings_update-manager_hide-window-after-update"
FEATURE_NAME="Update Manager"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Hide the update manager after applying updates"
FEATURE_TITLE_EN="Updates: hide window after updating"
FEATURE_TITLE_DE="Aktualisierungen: Fenster danach verbergen"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="The Update Manager window closes automatically after updates have been installed."
FEATURE_DOC_DE="Das Fenster der Aktualisierungsverwaltung wird nach dem Installieren der Aktualisierungen automatisch geschlossen."
FEATURE_GUI_EN="Update Manager → Edit → Preferences → Options → Interface → Hide the update manager after applying updates"
FEATURE_GUI_DE="Aktualisierungsverwaltung → Bearbeiten → Einstellungen → Optionen → Oberfläche → Nach dem Anwenden der Aktualisierungen die Aktualisierungsverwaltung verbergen"
FEATURE_SHOT_CMD="mintupdate"
FEATURE_SHOT_PRE="pkill -f mintUpdate/mintUpdate.py"
FEATURE_SHOT_STEPS_EN="Edit|Preferences|Options"
FEATURE_SHOT_STEPS_DE="Bearbeiten|Einstellungen|Optionen"
FEATURE_SHOT_TARGET_EN="Hide the update manager after applying updates"
FEATURE_SHOT_TARGET_DE="Nach dem Anwenden der Aktualisierungen die Aktualisierungsverwaltung verbergen"

run_feature() {
    dconf write /com/linuxmint/updates/hide-window-after-update true
}
