FEATURE_ID="media_video-downloader"
FEATURE_NAME="Video downloader (Video Downloader)"
FEATURE_CATEGORY="Media"
FEATURE_DESC="Install Video Downloader via flatpak"
FEATURE_TITLE_EN="Install Video Downloader"
FEATURE_TITLE_DE="Video Downloader installieren"
FEATURE_DEFAULT="false"
FEATURE_DOC_EN="Installs 'Video Downloader' from Flathub, a simple program to download videos (e.g. from YouTube) by pasting the link."
FEATURE_DOC_DE="Installiert „Video Downloader“ von Flathub, ein einfaches Programm, um Videos (z. B. von YouTube) durch Einfügen des Links herunterzuladen."

run_feature() {
    local remote="flathub"
    local application="com.github.unrud.VideoDownloader"
    sudo flatpak install -y "$remote" "$application"
}
