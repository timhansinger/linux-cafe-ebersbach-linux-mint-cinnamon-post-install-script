FEATURE_ID="media_webcam-software"
FEATURE_NAME="Webcam software (Cheese)"
FEATURE_CATEGORY="Media"
FEATURE_DESC="Install Cheese package via apt (Webcam)"
FEATURE_TITLE_EN="Install Cheese (webcam)"
FEATURE_TITLE_DE="Cheese installieren (Webcam)"
FEATURE_DEFAULT="false"
FEATURE_DOC_EN="Installs Cheese, a simple program to take photos and videos with the webcam. Useful to test whether the webcam works."
FEATURE_DOC_DE="Installiert Cheese, ein einfaches Programm für Fotos und Videos mit der Webcam. Praktisch, um zu prüfen, ob die Webcam funktioniert."

run_feature() {
    sudo apt-get install -y cheese
}
