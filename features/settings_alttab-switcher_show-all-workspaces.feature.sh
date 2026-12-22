FEATURE_ID="settings_alttab-switcher_show-all-workspaces"
FEATURE_NAME="Alt-Tab switcher"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Show windows from all workspaces"
FEATURE_TITLE_EN="Alt-Tab: windows from all workspaces"
FEATURE_TITLE_DE="Alt-Tab: Fenster aller Arbeitsflächen"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Alt+Tab also shows windows that are open on other workspaces, so no window gets 'lost' on a workspace by accident."
FEATURE_DOC_DE="Alt+Tab zeigt auch Fenster an, die auf anderen Arbeitsflächen geöffnet sind, damit kein Fenster versehentlich auf einer Arbeitsfläche „verloren geht“."
FEATURE_GUI_EN="System Settings → Windows → Alt-Tab → Show windows from all workspaces"
FEATURE_GUI_DE="Systemeinstellungen → Fenster → Alt-Tab → Fenster von allen Arbeitsflächen anzeigen"
FEATURE_SHOT_CMD="cinnamon-settings windows"
FEATURE_SHOT_STEPS_EN="Alt-Tab"
FEATURE_SHOT_STEPS_DE="Alt-Tab"
FEATURE_SHOT_TARGET_EN="Show windows from all workspaces"
FEATURE_SHOT_TARGET_DE="Fenster von allen Arbeitsflächen anzeigen"

run_feature() {
    dconf write /org/cinnamon/alttab-switcher-show-all-workspaces true
}
