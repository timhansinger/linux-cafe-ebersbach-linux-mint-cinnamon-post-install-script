FEATURE_ID="media_ffmpeg"
FEATURE_NAME="FFmpeg"
FEATURE_CATEGORY="Media"
FEATURE_DESC="Install FFmpeg package via apt"
FEATURE_TITLE_EN="Install FFmpeg (video formats)"
FEATURE_TITLE_DE="FFmpeg installieren (Videoformate)"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Installs FFmpeg, a command line tool to convert and process audio and video files. Many other programs use it in the background."
FEATURE_DOC_DE="Installiert FFmpeg, ein Kommandozeilenwerkzeug zum Umwandeln und Bearbeiten von Audio- und Videodateien. Viele andere Programme nutzen es im Hintergrund."

run_feature() {
    sudo apt-get install -y ffmpeg
}
