FEATURE_ID="software_gparted"
FEATURE_NAME="GParted"
FEATURE_CATEGORY="Software"
FEATURE_DESC="Install GParted package via apt"
FEATURE_TITLE_EN="Install GParted (partitions)"
FEATURE_TITLE_DE="GParted installieren (Partitionen)"
FEATURE_DEFAULT="false"
FEATURE_DOC_EN="Installs GParted, a program to view and change partitions on hard drives and USB sticks (create, resize, format). Use with care, wrong changes can delete data."
FEATURE_DOC_DE="Installiert GParted, ein Programm zum Anzeigen und Ändern von Partitionen auf Festplatten und USB-Sticks (anlegen, Größe ändern, formatieren). Mit Vorsicht verwenden, falsche Änderungen können Daten löschen."

run_feature() {
    sudo apt-get install -y gparted
}
