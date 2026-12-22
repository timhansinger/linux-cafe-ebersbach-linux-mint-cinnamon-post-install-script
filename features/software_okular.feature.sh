FEATURE_ID="software_okular"
FEATURE_NAME="Okular"
FEATURE_CATEGORY="Software"
FEATURE_DESC="Install Okular package via apt"
FEATURE_TITLE_EN="Install Okular (PDF viewer)"
FEATURE_TITLE_DE="Okular installieren (PDF-Betrachter)"
FEATURE_DEFAULT="true"
FEATURE_DOC_EN="Installs Okular, a document viewer for PDF and other formats. It can also add notes and highlights to PDFs and fill in PDF forms."
FEATURE_DOC_DE="Installiert Okular, ein Anzeigeprogramm für PDF- und andere Dokumente. Damit lassen sich auch Notizen und Markierungen in PDFs einfügen und PDF-Formulare ausfüllen."

run_feature() {
    sudo apt-get install -y okular
}
