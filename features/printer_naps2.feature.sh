FEATURE_ID="printer_naps2"
FEATURE_NAME="NAPS2"
FEATURE_CATEGORY="Printer/Scanner"
FEATURE_DESC="Install NAPS2 via flatpak"
FEATURE_TITLE_EN="Install NAPS2 (scan documents to PDF)"
FEATURE_TITLE_DE="NAPS2 installieren (Dokumente als PDF scannen)"
FEATURE_DEFAULT="false"
FEATURE_DOC_EN="Installs NAPS2 (Not Another PDF Scanner) from Flathub, a simple program to scan documents, rotate and sort the pages and save them as PDF or image. It can also recognize text (OCR), so the PDF becomes searchable."
FEATURE_DOC_DE="Installiert NAPS2 (Not Another PDF Scanner) von Flathub, ein einfaches Programm, um Dokumente zu scannen, die Seiten zu drehen und zu sortieren und als PDF oder Bild zu speichern. Es kann auch Text erkennen (OCR), sodass die PDF durchsuchbar wird."

run_feature() {
    local remote="flathub"
    local application="com.naps2.Naps2"
    sudo flatpak install -y "$remote" "$application"
}
