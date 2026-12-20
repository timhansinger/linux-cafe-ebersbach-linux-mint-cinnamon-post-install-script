FEATURE_ID="settings_update-manager_hide-window-after-update"
FEATURE_NAME="Update Manager"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Hide the update manager after applying updates"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="The Update Manager window closes automatically after updates have been installed."
FEATURE_DOC_DE="Das Fenster der Aktualisierungsverwaltung wird nach dem Installieren der Aktualisierungen automatisch geschlossen."
FEATURE_GUI_EN="Update Manager → Edit → Preferences → Options → Interface → Hide the update manager after applying updates"
FEATURE_GUI_DE="Aktualisierungsverwaltung → Bearbeiten → Einstellungen → Optionen → Oberfläche → Nach dem Anwenden der Aktualisierungen die Aktualisierungsverwaltung verbergen"

run_feature() {
    dconf write /com/linuxmint/updates/hide-window-after-update true
}
