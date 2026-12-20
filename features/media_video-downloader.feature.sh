FEATURE_ID="media_video-downloader"
FEATURE_NAME="Video downloader (Video Downloader)"
FEATURE_CATEGORY="Media"
FEATURE_DESC="Install Video Downloader via flatpak"
FEATURE_DEFAULT="false"

run_feature() {
    local remote="flathub"
    local application="com.github.unrud.VideoDownloader"
    sudo flatpak install -y "$remote" "$application"
}
