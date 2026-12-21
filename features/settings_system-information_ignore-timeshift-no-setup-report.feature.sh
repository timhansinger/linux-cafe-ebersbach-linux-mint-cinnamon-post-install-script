FEATURE_ID="settings_system-information_ignore-timeshift-no-setup-report"
FEATURE_NAME="System Information"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Ignore the timeshift-no-setup report"
FEATURE_TITLE_EN="System reports: ignore Timeshift reminder"
FEATURE_TITLE_DE="Systemberichte: Timeshift-Hinweis ignorieren"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Hides the system report 'Set up the system restore utility' (Timeshift not configured), so no warning icon about it appears in the panel. The report tray icon is restarted so that the warning disappears immediately. Reports you have already ignored stay ignored."
FEATURE_DOC_DE="Blendet den Systembericht „Das Systemwiederherstellungsprogramm einrichten“ (Timeshift nicht eingerichtet) aus, sodass dafür kein Warnsymbol in der Leiste erscheint. Das Leistensymbol der Systemberichte wird neu gestartet, damit die Warnung sofort verschwindet. Bereits ignorierte Berichte bleiben ignoriert."
FEATURE_GUI_EN="System Reports → select the report 'Set up the system restore utility' → Ignore this report"
FEATURE_GUI_DE="Systemberichte → Bericht „Das Systemwiederherstellungsprogramm einrichten“ auswählen → Diesen Bericht ignorieren"

run_feature() {
    local report="timeshift-no-setup"
    local current new_list

    # Add the report to the ignore list (keep reports that are already ignored)
    current=$(gsettings get com.linuxmint.report ignored-reports)
    new_list=$(python3 -c '
import ast, sys
current, report = sys.argv[1], sys.argv[2]
items = ast.literal_eval(current.replace("@as ", "", 1))
if report not in items:
    items.append(report)
print("[" + ", ".join(repr(i) for i in items) + "]")
' "$current" "$report") || return 1
    gsettings set com.linuxmint.report ignored-reports "$new_list"

    # The tray reads the list only at startup (and on its periodic refresh),
    # so restart it to remove the warning icon right away.
    if pgrep -x mintreport-tray >/dev/null || pgrep -f mintreport/tray.py >/dev/null; then
        pkill -x mintreport-tray
        pkill -f mintreport/tray.py
        sleep 1
        setsid -f mintreport-tray >/dev/null 2>&1 </dev/null
    fi
}
