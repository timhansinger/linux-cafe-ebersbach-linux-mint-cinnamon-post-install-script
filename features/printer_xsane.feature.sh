FEATURE_ID="printer_xsane"
FEATURE_NAME="XSane"
FEATURE_CATEGORY="Printer/Scanner"
FEATURE_DESC="Install XSane package via apt"
FEATURE_TITLE_EN="Install XSane (scanner)"
FEATURE_TITLE_DE="XSane installieren (Scanner)"
FEATURE_DEFAULT="false"
FEATURE_DOC_EN="Installs XSane, a scanning program with many detailed settings (resolution, color correction, preview area, multi-page scans and more). Useful when the preinstalled Document Scanner offers too few options."
FEATURE_DOC_DE="Installiert XSane, ein Scanprogramm mit vielen genauen Einstellungen (Auflösung, Farbkorrektur, Vorschaubereich, mehrseitige Scans und mehr). Praktisch, wenn die vorinstallierte Dokumentenerfassung zu wenige Möglichkeiten bietet."

run_feature() {
    sudo apt-get install -y xsane
}
