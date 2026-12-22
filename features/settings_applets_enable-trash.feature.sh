FEATURE_ID="settings_applets_enable-trash"
FEATURE_NAME="Applets"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Enable trash icon"
FEATURE_TITLE_EN="Panel: add trash applet"
FEATURE_TITLE_DE="Leiste: Papierkorb-Applet hinzufügen"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Adds the Trash applet to the right side of the panel. It shows whether the trash contains files, opens the trash with a click and can empty it via right-click."
FEATURE_DOC_DE="Fügt das Papierkorb-Applet auf der rechten Seite der Leiste hinzu. Es zeigt an, ob sich Dateien im Papierkorb befinden, öffnet ihn per Klick und kann ihn per Rechtsklick leeren."
FEATURE_GUI_EN="System Settings → Applets → Trash → + (Add to panel)"
FEATURE_GUI_DE="Systemeinstellungen → Applets → Papierkorb → + (Zur Leiste hinzufügen)"
FEATURE_SHOT_CMD="cinnamon-settings applets"
FEATURE_SHOT_TARGET_EN="Trash"
FEATURE_SHOT_TARGET_DE="Papierkorb"
FEATURE_SHOT_SEARCH_EN="Trash"
FEATURE_SHOT_SEARCH_DE="Papierkorb"

run_feature() {
    local applet_name="trash@cinnamon.org"
    local applet_position=1
    local applet_zone=right

    local feature_dir
    local insert_helper
    feature_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
    insert_helper="$feature_dir/insert_menu_item.helper.sh"
    bash "$insert_helper" --item $applet_name --zone $applet_zone --position $applet_position
}
