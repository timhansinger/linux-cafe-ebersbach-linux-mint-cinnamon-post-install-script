FEATURE_ID="settings_alttab-switcher_change-style-to-coverflow"
FEATURE_NAME="Alt-Tab switcher"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Change style to 'coverflow'"
FEATURE_TITLE_EN="Alt-Tab: coverflow (3D) style"
FEATURE_TITLE_DE="Alt-Tab: Stil Bilderfluss (3D)"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Changes the look of the window switcher that appears when pressing Alt+Tab to 'Coverflow (3D)': the open windows are shown as large 3D previews instead of small icons."
FEATURE_DOC_DE="Ändert das Aussehen des Fensterwechslers, der beim Drücken von Alt+Tab erscheint, auf „Bilderfluss (3D)“: Die offenen Fenster werden als große 3D-Vorschauen statt als kleine Symbole angezeigt."
FEATURE_GUI_EN="System Settings → Windows → Alt-Tab → Alt-Tab switcher style → Coverflow (3D)"
FEATURE_GUI_DE="Systemeinstellungen → Fenster → Alt-Tab → Stil des Alt-Tab-Umschalters → Bilderfluss (3D)"
FEATURE_SHOT_CMD="cinnamon-settings windows"
FEATURE_SHOT_STEPS_EN="Alt-Tab"
FEATURE_SHOT_STEPS_DE="Alt-Tab"
FEATURE_SHOT_TARGET_EN="Alt-Tab switcher style"
FEATURE_SHOT_TARGET_DE="Stil des Alt-Tab-Umschalters"

run_feature() {
    # INFO: The format "'coverflow'" or "'icons'" is important
    dconf write /org/cinnamon/alttab-switcher-style "'coverflow'"
}
