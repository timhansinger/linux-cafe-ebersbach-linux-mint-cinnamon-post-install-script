FEATURE_ID="printer_hplip"
FEATURE_NAME="HP Linux Printing and Imaging System (HPLIP)"
FEATURE_CATEGORY="Printer/Scanner"
FEATURE_DESC="Install HPLIP package via apt"
FEATURE_TITLE_EN="Install HPLIP (HP printers and scanners)"
FEATURE_TITLE_DE="HPLIP installieren (HP-Drucker und -Scanner)"
FEATURE_DEFAULT="false"
FEATURE_DOC_EN="Installs HPLIP, the official drivers and tools for HP printers and scanners. Only needed for HP devices that do not work out of the box."
FEATURE_DOC_DE="Installiert HPLIP, die offiziellen Treiber und Werkzeuge für HP-Drucker und -Scanner. Nur nötig für HP-Geräte, die nicht von selbst funktionieren."

run_feature() {
    sudo apt-get install -y hplip
}
