FEATURE_ID="media_vlc"
FEATURE_NAME="VLC"
FEATURE_CATEGORY="Media"
FEATURE_DESC="Install VLC package via apt"
FEATURE_TITLE_EN="Install VLC media player"
FEATURE_TITLE_DE="VLC Media Player installieren"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Installs the VLC media player, which plays almost every audio and video format as well as DVDs."
FEATURE_DOC_DE="Installiert den VLC Media Player, der fast alle Audio- und Videoformate sowie DVDs abspielt."

run_feature() {
    sudo apt-get install -y vlc
}
