FEATURE_ID="desktop-shortcuts"
FEATURE_NAME="Desktop shortcuts"
FEATURE_CATEGORY="Support"
FEATURE_DESC="Create desktop shortcuts"
FEATURE_DEFAULT="true"

run_feature() {
    local feature_dir desktop_dir
    feature_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

    desktop_dir=$(xdg-user-dir DESKTOP 2>/dev/null)
    # xdg-user-dir returns $HOME when DESKTOP is unset -> fall back to ~/Desktop
    if [ -z "$desktop_dir" ] || [ "$desktop_dir" = "$HOME" ]; then
        desktop_dir="$HOME/Desktop"
    fi

    mkdir -p "$desktop_dir"
    cp -rf "$feature_dir/desktop/." "$desktop_dir/"
}
