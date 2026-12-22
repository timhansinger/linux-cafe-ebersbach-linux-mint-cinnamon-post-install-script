FEATURE_ID="settings_alttab-switcher_show-current-monitor"
FEATURE_NAME="Alt-Tab switcher"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Show windows from current monitor"
FEATURE_TITLE_EN="Alt-Tab: only windows of the current monitor"
FEATURE_TITLE_DE="Alt-Tab: nur Fenster des aktuellen Bildschirms"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="With multiple monitors, Alt+Tab only shows the windows of the monitor you are currently working on."
FEATURE_DOC_DE="Bei mehreren Bildschirmen zeigt Alt+Tab nur die Fenster des Bildschirms an, auf dem man gerade arbeitet."
FEATURE_GUI_EN="System Settings → Windows → Alt-Tab → Show windows from current monitor"
FEATURE_GUI_DE="Systemeinstellungen → Fenster → Alt-Tab → Fenster des aktuellen Bildschirms anzeigen"
FEATURE_SHOT_CMD="cinnamon-settings windows"
FEATURE_SHOT_STEPS_EN="Alt-Tab"
FEATURE_SHOT_STEPS_DE="Alt-Tab"
FEATURE_SHOT_TARGET_EN="Show windows from current monitor"
FEATURE_SHOT_TARGET_DE="Fenster des aktuellen Bildschirms anzeigen"

run_feature() {
    dconf write /org/cinnamon/alttab-switcher-show-current-monitor true
}
