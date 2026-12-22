FEATURE_ID="software_cd-dvd-burning"
FEATURE_NAME="CD/DVD burning"
FEATURE_CATEGORY="Software"
FEATURE_DESC="Install K3b package via apt (CD/DVD burning)"
FEATURE_TITLE_EN="Install K3b (CD/DVD burning)"
FEATURE_TITLE_DE="K3b installieren (CDs/DVDs brennen)"
FEATURE_DEFAULT="false"
FEATURE_DOC_EN="Installs K3b, a program to burn CDs and DVDs (data discs, audio CDs, ISO images) and to copy discs."
FEATURE_DOC_DE="Installiert K3b, ein Programm zum Brennen von CDs und DVDs (Daten-CDs, Audio-CDs, ISO-Abbilder) und zum Kopieren von Datenträgern."

run_feature() {
    sudo apt-get install -y k3b
}
