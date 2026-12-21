FEATURE_ID="settings_nemo_disable-delete-command-that-bypasses-trash"
FEATURE_NAME="Nemo"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Disable a Delete command that bypasses Trash"
FEATURE_TITLE_EN="Nemo: hide 'Delete' that bypasses trash"
FEATURE_TITLE_DE="Nemo: „Löschen“ ohne Papierkorb ausblenden"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Removes the 'Delete' entry (delete permanently without trash) from the file manager's right-click menu. Files can then only be moved to the trash, so nothing gets lost by accident."
FEATURE_DOC_DE="Entfernt den Eintrag „Löschen“ (endgültig löschen ohne Papierkorb) aus dem Rechtsklick-Menü der Dateiverwaltung. Dateien können dann nur in den Papierkorb verschoben werden, sodass nichts versehentlich verloren geht."
FEATURE_GUI_EN="Files (Nemo) → Edit → Preferences → Behavior → Trash → Include a Delete command that bypasses Trash (off)"
FEATURE_GUI_DE="Dateien (Nemo) → Bearbeiten → Einstellungen → Verhalten → Papierkorb → Einen Löschbefehl bereitstellen, der den Papierkorb umgeht (aus)"
FEATURE_SHOT_CMD="nemo"
FEATURE_SHOT_PRE="nemo -q"
FEATURE_SHOT_STEPS_EN="Edit|Preferences|Behavior"
FEATURE_SHOT_STEPS_DE="Bearbeiten|Einstellungen|Verhalten"
FEATURE_SHOT_TARGET_EN="Include a Delete command that bypasses Trash"
FEATURE_SHOT_TARGET_DE="Einen Löschbefehl bereitstellen, der den Papierkorb umgeht"

run_feature() {
    dconf write /org/nemo/preferences/enable-delete false
}
