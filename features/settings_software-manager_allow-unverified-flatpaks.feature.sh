FEATURE_ID="settings_software-manager_allow-unverified-flatpaks"
FEATURE_NAME="Software Manager"
FEATURE_CATEGORY="Settings"
FEATURE_DESC="Show unverified Flatpaks (not recommended)"
FEATURE_TITLE_EN="Software Manager: show unverified Flatpaks"
FEATURE_TITLE_DE="Anwendungsverwaltung: unverifizierte Flatpaks"
FEATURE_DEFAULT="false"
FEATURE_DOC_EN="Also shows Flatpak apps in the Software Manager that are not published by the original developer (unverified). Not recommended, because the origin of these packages is not confirmed."
FEATURE_DOC_DE="Zeigt in der Anwendungsverwaltung auch Flatpak-Programme an, die nicht vom ursprünglichen Entwickler veröffentlicht wurden (nicht verifiziert). Nicht empfohlen, da die Herkunft dieser Pakete nicht bestätigt ist."
FEATURE_GUI_EN="Software Manager → menu (☰) → Preferences → Flatpaks → Show unverified Flatpaks (not recommended)"
FEATURE_GUI_DE="Anwendungsverwaltung → Menü (☰) → Einstellungen → Flatpaks → Nicht verifizierte Flatpaks anzeigen (nicht empfohlen)"

run_feature() {
    dconf write /com/linuxmint/install/allow-unverified-flatpaks true
}
