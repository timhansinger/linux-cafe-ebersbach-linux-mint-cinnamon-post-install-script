FEATURE_ID="settings_update-manager_tracker-security-only"
FEATURE_NAME="Update Manager"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Only show notifications for security and kernel updates"
FEATURE_TITLE_EN="Updates: notify only for security/kernel"
FEATURE_TITLE_DE="Aktualisierungen: nur Sicherheit/Kernel melden"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="The Update Manager only shows a notification for important security and kernel updates, not for every normal update."
FEATURE_DOC_DE="Die Aktualisierungsverwaltung zeigt nur bei wichtigen Sicherheits- und Kernel-Aktualisierungen eine Benachrichtigung an, nicht bei jeder normalen Aktualisierung."
FEATURE_GUI_EN="Update Manager → Edit → Preferences → Options → Notifications → Only show notifications for security and kernel updates"
FEATURE_GUI_DE="Aktualisierungsverwaltung → Bearbeiten → Einstellungen → Optionen → Benachrichtigungen → Nur Benachrichtigungen für Sicherheits- und Kernel-Aktualisierungen anzeigen"
FEATURE_SHOT_CMD="mintupdate"
FEATURE_SHOT_PRE="pkill -f mintUpdate/mintUpdate.py"
FEATURE_SHOT_STEPS_EN="Edit|Preferences|Options"
FEATURE_SHOT_STEPS_DE="Bearbeiten|Einstellungen|Optionen"
FEATURE_SHOT_TARGET_EN="Only show notifications for security and kernel updates"
FEATURE_SHOT_TARGET_DE="Nur Benachrichtigungen für Sicherheits- und Kernel-Aktualisierungen anzeigen"

run_feature() {
    dconf write /com/linuxmint/updates/tracker-security-only true
}
