FEATURE_ID="fonts_ttf-mscorefonts-installer"
FEATURE_NAME="TTF MSCoreFonts Installer"
FEATURE_CATEGORY="Fonts"
FEATURE_DESC="Installer for Microsoft TrueType core fonts via apt"
FEATURE_TITLE_EN="Install Microsoft fonts (Arial, …)"
FEATURE_TITLE_DE="Microsoft-Schriften installieren (Arial, …)"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Installs the Microsoft core fonts (e.g. Arial, Times New Roman, Courier New, Verdana, Georgia, Comic Sans MS). Documents created with Microsoft Office then look the same as on Windows. The license (EULA) is accepted automatically so the installation does not stop with a question."
FEATURE_DOC_DE="Installiert die Microsoft-Standardschriften (z. B. Arial, Times New Roman, Courier New, Verdana, Georgia, Comic Sans MS). Mit Microsoft Office erstellte Dokumente sehen dann genauso aus wie unter Windows. Die Lizenz (EULA) wird automatisch akzeptiert, damit die Installation nicht mit einer Rückfrage anhält."

run_feature() {
    # sudo apt-get install -y ttf-mscorefonts-installer </dev/tty >/dev/tty

    echo "ttf-mscorefonts-installer msttcorefonts/accepted-mscorefonts-eula select true" | sudo debconf-set-selections
    sudo apt-get install -y ttf-mscorefonts-installer

    # sudo dpkg --configure -a
}
