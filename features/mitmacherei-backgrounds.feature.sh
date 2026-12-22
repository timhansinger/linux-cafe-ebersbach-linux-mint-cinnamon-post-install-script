FEATURE_ID="mitmacherei-backgrounds"
FEATURE_NAME="mitmacherei Backgrounds"
FEATURE_CATEGORY="Wallpaper"
FEATURE_DESC="Install mitmacherei Backgrounds"
FEATURE_TITLE_EN="Install and set mitmacherei wallpapers"
FEATURE_TITLE_DE="mitmacherei-Hintergrundbilder einrichten"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Copies the mitmacherei wallpapers to /usr/share/backgrounds/mitmacherei, registers them as a wallpaper collection and sets mitmacherei11.jpg as the current desktop background."
FEATURE_DOC_DE="Kopiert die mitmacherei-Hintergrundbilder nach /usr/share/backgrounds/mitmacherei, meldet sie als Hintergrundbild-Sammlung an und setzt mitmacherei11.jpg als aktuellen Schreibtischhintergrund."
FEATURE_GUI_EN="System Settings → Backgrounds → mitmacherei"
FEATURE_GUI_DE="Systemeinstellungen → Hintergrundbilder → mitmacherei"
FEATURE_SHOT_CMD="cinnamon-settings backgrounds"
FEATURE_SHOT_STEPS_EN="Mitmacherei"
FEATURE_SHOT_STEPS_DE="Mitmacherei"
# Sidebar entry + the default wallpaper (mitmacherei11.jpg, see mitmacherei.xml)
FEATURE_SHOT_TARGET_EN="Mitmacherei|Pinguin (11)"
FEATURE_SHOT_TARGET_DE="Mitmacherei|Pinguin (11)"

run_feature() {
    local feature_dir
    feature_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
    sudo cp -rf $feature_dir/mitmacherei-backgrounds/mitmacherei /usr/share/backgrounds/
    sudo cp -f $feature_dir/mitmacherei-backgrounds/mitmacherei.xml /usr/share/cinnamon-background-properties/

    # Set default wallpaper
    local default_wallpaper="file:///usr/share/backgrounds/mitmacherei/mitmacherei11.jpg"
    dconf write /org/cinnamon/desktop/background/picture-uri "'$default_wallpaper'"
}
