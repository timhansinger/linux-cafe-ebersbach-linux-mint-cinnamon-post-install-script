FEATURE_ID="fonts_remove-noto-fonts"
FEATURE_NAME="Remove Noto fonts"
FEATURE_CATEGORY="Fonts"
FEATURE_DESC="Removes most Noto fonts via apt purge"
FEATURE_TITLE_EN="Remove most Noto fonts"
FEATURE_TITLE_DE="Die meisten Noto-Schriften entfernen"
FEATURE_DEFAULT="false"
FEATURE_DOC_EN="Removes most of the large Noto font family (fonts-noto-core, fonts-noto-cjk, fonts-noto-color-emoji) and rebuilds the font cache. This makes the font list in applications like LibreOffice much shorter. Downside: Chinese/Japanese/Korean characters and colored emojis may no longer be displayed correctly. fonts-noto-mono is kept, because some Chromium based browsers depend on it."
FEATURE_DOC_DE="Entfernt den Großteil der umfangreichen Noto-Schriftfamilie (fonts-noto-core, fonts-noto-cjk, fonts-noto-color-emoji) und baut den Schriftarten-Cache neu auf. Dadurch wird die Schriftliste in Programmen wie LibreOffice deutlich kürzer. Nachteil: Chinesische/japanische/koreanische Zeichen und farbige Emojis werden eventuell nicht mehr richtig angezeigt. fonts-noto-mono bleibt erhalten, da einige Chromium-basierte Browser davon abhängen."

run_feature() {
    # INFO: we keep fonts-noto-mono since some chromium based browsers depend on it and would be installed then as well
    sudo apt purge -y fonts-noto-core fonts-noto-cjk fonts-noto-color-emoji
    fc-cache -fv
}
