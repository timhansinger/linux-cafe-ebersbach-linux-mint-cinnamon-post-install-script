FEATURE_ID="settings_applets_show-desktop-to-left-side"
FEATURE_NAME="Applets"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Move the 'Show Desktop' applet to the left side"
FEATURE_TITLE_EN="Panel: 'Show desktop' button to the left"
FEATURE_TITLE_DE="Leiste: „Schreibtisch anzeigen“ nach links"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Moves the 'Show desktop' button (Corner bar applet, normally at the far right of the panel) to the far left of the panel, next to the menu."
FEATURE_DOC_DE="Verschiebt die Schaltfläche „Schreibtisch anzeigen“ (Applet Eckleiste, normalerweise ganz rechts in der Leiste) ganz nach links in der Leiste, neben das Menü."
FEATURE_GUI_EN="Right-click the panel → Panel edit mode → drag the Corner bar applet to the left"
FEATURE_GUI_DE="Rechtsklick auf die Leiste → Leistenbearbeitungsmodus → das Applet Eckleiste nach links ziehen"

run_feature() {
    local applet_name="cornerbar@cinnamon.org"
    local applet_position=0
    local applet_zone=left

    local feature_dir
    local insert_helper
    feature_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
    insert_helper="$feature_dir/insert_menu_item.helper.sh"
    bash "$insert_helper" --item $applet_name --zone $applet_zone --position $applet_position --move
}
