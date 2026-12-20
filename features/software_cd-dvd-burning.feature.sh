FEATURE_ID="software_cd-dvd-burning"
FEATURE_NAME="CD/DVD burning"
FEATURE_CATEGORY="Software"
FEATURE_DESC="Install K3b package via apt (CD/DVD burning)"
FEATURE_DEFAULT="false"

run_feature() {
    sudo apt-get install -y k3b
}
