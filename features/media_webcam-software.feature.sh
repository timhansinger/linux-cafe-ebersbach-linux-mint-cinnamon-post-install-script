FEATURE_ID="media_webcam-software"
FEATURE_NAME="Webcam software (Cheese)"
FEATURE_CATEGORY="Media"
FEATURE_DESC="Install Cheese package via apt (Webcam)"
FEATURE_DEFAULT="false"

run_feature() {
    sudo apt-get install -y cheese
}
