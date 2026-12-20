FEATURE_ID="settings_system-information_ignore-timeshift-no-setup-report"
FEATURE_NAME="System Information"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Ignore the timeshift-no-setup report"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Hides the system report 'Set up the system restore utility' (Timeshift not configured), so no warning icon about it appears in the panel."
FEATURE_DOC_DE="Blendet den Systembericht „Das Systemwiederherstellungsprogramm einrichten“ (Timeshift nicht eingerichtet) aus, sodass dafür kein Warnsymbol in der Leiste erscheint."
FEATURE_GUI_EN="System Reports → select the report 'Set up the system restore utility' → Ignore this report"
FEATURE_GUI_DE="Systemberichte → Bericht „Das Systemwiederherstellungsprogramm einrichten“ auswählen → Diesen Bericht ignorieren"

run_feature() {
    dconf write /com/linuxmint/report/ignored-reports "@as ['timeshift-no-setup']"
}
