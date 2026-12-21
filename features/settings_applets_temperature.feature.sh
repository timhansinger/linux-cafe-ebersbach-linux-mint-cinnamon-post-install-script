FEATURE_ID="settings_applets_temperature"
FEATURE_NAME="Applets"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Install Temperature applet (temperature@fevimu)"
FEATURE_TITLE_EN="Panel: add CPU temperature applet"
FEATURE_TITLE_DE="Leiste: CPU-Temperatur-Applet hinzufügen"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Downloads the 'Temperature' applet (temperature@fevimu) from Cinnamon Spices and adds it to the right side of the panel. It shows the CPU temperature."
FEATURE_DOC_DE="Lädt das Applet „Temperature“ (temperature@fevimu) von Cinnamon Spices herunter und fügt es auf der rechten Seite der Leiste hinzu. Es zeigt die CPU-Temperatur an."
FEATURE_GUI_EN="System Settings → Applets → Download → Temperature → install, then + (Add to panel)"
FEATURE_GUI_DE="Systemeinstellungen → Applets → Herunterladen → Temperature → installieren, dann + (Zur Leiste hinzufügen)"
FEATURE_SHOT_CMD="cinnamon-settings applets"
FEATURE_SHOT_TARGET_EN="Temperature"
FEATURE_SHOT_TARGET_DE="Temperature"
FEATURE_SHOT_SEARCH_EN="Temperature"
FEATURE_SHOT_SEARCH_DE="Temperature"

run_feature() {
    local applets_dir="$HOME/.local/share/cinnamon/applets"
    local applet_name="temperature@fevimu"
    local applet_dir="$applets_dir/$applet_name"
    local applet_zip_url="https://cinnamon-spices.linuxmint.com/files/applets/temperature@fevimu.zip"
    local tmp_zip

    if [ -d "$applet_dir" ]; then
        echo "[SKIP] Temperature applet already installed: $applet_dir"
    else
        mkdir -p "$applets_dir"
        tmp_zip=$(mktemp --suffix=".zip")

        wget -O "$tmp_zip" "$applet_zip_url"
        unzip "$tmp_zip" -d "$applets_dir"
        rm -f "$tmp_zip"
    fi

    local applet_position=1
    local applet_zone=right

    local feature_dir
    local insert_helper
    feature_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
    insert_helper="$feature_dir/insert_menu_item.helper.sh"
    bash "$insert_helper" --item $applet_name --zone $applet_zone --position $applet_position
}
