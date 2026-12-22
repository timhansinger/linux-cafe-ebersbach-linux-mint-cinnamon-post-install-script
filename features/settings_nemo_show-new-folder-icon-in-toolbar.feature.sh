FEATURE_ID="settings_nemo_show-new-folder-icon-in-toolbar"
FEATURE_NAME="Nemo"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Show New Folder icon in Toolbar"
FEATURE_TITLE_EN="Nemo: 'New folder' button in the toolbar"
FEATURE_TITLE_DE="Nemo: Knopf „Neuer Ordner“ in Werkzeugleiste"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Shows a 'New folder' button in the file manager's toolbar, so creating folders works with a single click."
FEATURE_DOC_DE="Zeigt in der Werkzeugleiste der Dateiverwaltung einen Knopf „Neuer Ordner“, sodass Ordner mit einem Klick angelegt werden können."
FEATURE_GUI_EN="Files (Nemo) → Edit → Preferences → Toolbar → Visible Buttons → New folder"
FEATURE_GUI_DE="Dateien (Nemo) → Bearbeiten → Einstellungen → Werkzeugleiste → Sichtbare Knöpfe → Neuer Ordner"
FEATURE_SHOT_CMD="nemo"
FEATURE_SHOT_PRE="nemo -q"
FEATURE_SHOT_STEPS_EN="Edit|Preferences|Toolbar"
FEATURE_SHOT_STEPS_DE="Bearbeiten|Einstellungen|Werkzeugleiste"
FEATURE_SHOT_TARGET_EN="New folder"
FEATURE_SHOT_TARGET_DE="Neuer Ordner"

run_feature() {
    dconf write /org/nemo/preferences/show-new-folder-icon-toolbar true
}
