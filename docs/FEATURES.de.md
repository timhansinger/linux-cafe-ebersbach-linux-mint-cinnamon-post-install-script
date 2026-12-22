# Linux Mint Cinnamon Nachinstallations-Skript – Funktionen

🇬🇧 [English version](FEATURES.en.md)

> Automatisch erzeugt von `generate-docs.sh` – bitte nicht von Hand bearbeiten, sondern die `FEATURE_DOC_*`/`FEATURE_GUI_*`-Felder in `features/*.feature.sh` ändern.

Diese Seite beschreibt alle Funktionen, die `run.sh` anbietet: was sie bewirken, wo man die Einstellung auch in der grafischen Oberfläche findet, und ob sie im Auswahlmenü standardmäßig vorausgewählt ist. Einstellungen gelten für das Benutzerkonto, mit dem das Skript ausgeführt wird.

## Kategorien

- [Browser](#category-browser)
- [Schriftarten](#category-fonts)
- [Medien](#category-media)
- [Drucker/Scanner](#category-printer-scanner)
- [Einstellungen](#category-settings)
- [Software](#category-software)
- [Support](#category-support)
- [Hintergrundbilder](#category-wallpaper)

<a id="category-browser"></a>

## Browser

| Funktion | Vorausgewählt |
|---|---|
| [Brave Browser installieren](#browser_brave) | ⬜ Nein |
| [Chromium installieren](#browser_chromium) | ⬜ Nein |
| [Google Chrome installieren](#browser_google-chrome) | ⬜ Nein |

<a id="browser_brave"></a>

### Brave Browser installieren

- **Vorausgewählt:** ⬜ Nein
- **Datei:** [`browser_brave.feature.sh`](../features/browser_brave.feature.sh)

**Was passiert:** Installiert den Webbrowser Brave mit dem offiziellen Installationsskript von brave.com. Dabei wird auch die Paketquelle von Brave eingerichtet, sodass Brave zusammen mit den normalen Systemaktualisierungen aktualisiert wird.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    curl -fsS https://dl.brave.com/install.sh | sh
}
```

</details>

<a id="browser_chromium"></a>

### Chromium installieren

- **Vorausgewählt:** ⬜ Nein
- **Datei:** [`browser_chromium.feature.sh`](../features/browser_chromium.feature.sh)

**Was passiert:** Installiert Chromium, den Open-Source-Browser, auf dem Google Chrome basiert, aus den Paketquellen von Linux Mint.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    sudo apt-get install -y chromium
}
```

</details>

<a id="browser_google-chrome"></a>

### Google Chrome installieren

- **Vorausgewählt:** ⬜ Nein
- **Datei:** [`browser_google-chrome.feature.sh`](../features/browser_google-chrome.feature.sh)

**Was passiert:** Lädt das offizielle .deb-Paket von Google Chrome von google.com herunter und installiert es. Dabei wird auch die Paketquelle von Google eingetragen, sodass Chrome über die Aktualisierungsverwaltung Updates erhält.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    # google-chrome-stable is not in the Ubuntu/Mint repos. Installing Google's
    # .deb also registers Google's apt repository, so Chrome gets regular updates.
    local deb
    deb="$(mktemp --suffix=.deb)" || return 1
    if wget -qO "$deb" https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb \
        && chmod 644 "$deb" \
        && sudo apt-get install -y "$deb"; then
        rm -f "$deb"
    else
        rm -f "$deb"
        return 1
    fi
}
```

</details>

<a id="category-fonts"></a>

## Schriftarten

| Funktion | Vorausgewählt |
|---|---|
| [Die meisten Noto-Schriften entfernen](#fonts_remove-noto-fonts) | ⬜ Nein |
| [Microsoft-Schriften installieren (Arial, …)](#fonts_ttf-mscorefonts-installer) | ✅ Ja |

<a id="fonts_remove-noto-fonts"></a>

### Die meisten Noto-Schriften entfernen

- **Vorausgewählt:** ⬜ Nein
- **Datei:** [`fonts_remove-noto-fonts.feature.sh`](../features/fonts_remove-noto-fonts.feature.sh)

**Was passiert:** Entfernt den Großteil der umfangreichen Noto-Schriftfamilie (fonts-noto-core, fonts-noto-cjk, fonts-noto-color-emoji) und baut den Schriftarten-Cache neu auf. Dadurch wird die Schriftliste in Programmen wie LibreOffice deutlich kürzer. Nachteil: Chinesische/japanische/koreanische Zeichen und farbige Emojis werden eventuell nicht mehr richtig angezeigt. fonts-noto-mono bleibt erhalten, da einige Chromium-basierte Browser davon abhängen.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    # INFO: we keep fonts-noto-mono since some chromium based browsers depend on it and would be installed then as well
    sudo apt purge -y fonts-noto-core fonts-noto-cjk fonts-noto-color-emoji
    fc-cache -fv
}
```

</details>

<a id="fonts_ttf-mscorefonts-installer"></a>

### Microsoft-Schriften installieren (Arial, …)

- **Vorausgewählt:** ✅ Ja
- **Datei:** [`fonts_ttf-mscorefonts-installer.feature.sh`](../features/fonts_ttf-mscorefonts-installer.feature.sh)

**Was passiert:** Installiert die Microsoft-Standardschriften (z. B. Arial, Times New Roman, Courier New, Verdana, Georgia, Comic Sans MS). Mit Microsoft Office erstellte Dokumente sehen dann genauso aus wie unter Windows. Die Lizenz (EULA) wird automatisch akzeptiert, damit die Installation nicht mit einer Rückfrage anhält.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    # sudo apt-get install -y ttf-mscorefonts-installer </dev/tty >/dev/tty

    echo "ttf-mscorefonts-installer msttcorefonts/accepted-mscorefonts-eula select true" | sudo debconf-set-selections
    sudo apt-get install -y ttf-mscorefonts-installer

    # sudo dpkg --configure -a
}
```

</details>

<a id="category-media"></a>

## Medien

| Funktion | Vorausgewählt |
|---|---|
| [FFmpeg installieren (Videoformate)](#media_ffmpeg) | ✅ Ja |
| [Video Downloader installieren](#media_video-downloader) | ⬜ Nein |
| [VLC Media Player installieren](#media_vlc) | ✅ Ja |
| [Cheese installieren (Webcam)](#media_webcam-software) | ⬜ Nein |

<a id="media_ffmpeg"></a>

### FFmpeg installieren (Videoformate)

- **Vorausgewählt:** ✅ Ja
- **Datei:** [`media_ffmpeg.feature.sh`](../features/media_ffmpeg.feature.sh)

**Was passiert:** Installiert FFmpeg, ein Kommandozeilenwerkzeug zum Umwandeln und Bearbeiten von Audio- und Videodateien. Viele andere Programme nutzen es im Hintergrund.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    sudo apt-get install -y ffmpeg
}
```

</details>

<a id="media_video-downloader"></a>

### Video Downloader installieren

- **Vorausgewählt:** ⬜ Nein
- **Datei:** [`media_video-downloader.feature.sh`](../features/media_video-downloader.feature.sh)

**Was passiert:** Installiert „Video Downloader“ von Flathub, ein einfaches Programm, um Videos (z. B. von YouTube) durch Einfügen des Links herunterzuladen.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    local remote="flathub"
    local application="com.github.unrud.VideoDownloader"
    sudo flatpak install -y "$remote" "$application"
}
```

</details>

<a id="media_vlc"></a>

### VLC Media Player installieren

- **Vorausgewählt:** ✅ Ja
- **Datei:** [`media_vlc.feature.sh`](../features/media_vlc.feature.sh)

**Was passiert:** Installiert den VLC Media Player, der fast alle Audio- und Videoformate sowie DVDs abspielt.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    sudo apt-get install -y vlc
}
```

</details>

<a id="media_webcam-software"></a>

### Cheese installieren (Webcam)

- **Vorausgewählt:** ⬜ Nein
- **Datei:** [`media_webcam-software.feature.sh`](../features/media_webcam-software.feature.sh)

**Was passiert:** Installiert Cheese, ein einfaches Programm für Fotos und Videos mit der Webcam. Praktisch, um zu prüfen, ob die Webcam funktioniert.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    sudo apt-get install -y cheese
}
```

</details>

<a id="category-printer-scanner"></a>

## Drucker/Scanner

| Funktion | Vorausgewählt |
|---|---|
| [HPLIP installieren (HP-Drucker und -Scanner)](#printer_hplip) | ⬜ Nein |
| [NAPS2 installieren (Dokumente als PDF scannen)](#printer_naps2) | ⬜ Nein |
| [XSane installieren (Scanner)](#printer_xsane) | ⬜ Nein |

<a id="printer_hplip"></a>

### HPLIP installieren (HP-Drucker und -Scanner)

- **Vorausgewählt:** ⬜ Nein
- **Datei:** [`printer_hplip.feature.sh`](../features/printer_hplip.feature.sh)

**Was passiert:** Installiert HPLIP, die offiziellen Treiber und Werkzeuge für HP-Drucker und -Scanner. Nur nötig für HP-Geräte, die nicht von selbst funktionieren.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    sudo apt-get install -y hplip
}
```

</details>

<a id="printer_naps2"></a>

### NAPS2 installieren (Dokumente als PDF scannen)

- **Vorausgewählt:** ⬜ Nein
- **Datei:** [`printer_naps2.feature.sh`](../features/printer_naps2.feature.sh)

**Was passiert:** Installiert NAPS2 (Not Another PDF Scanner) von Flathub, ein einfaches Programm, um Dokumente zu scannen, die Seiten zu drehen und zu sortieren und als PDF oder Bild zu speichern. Es kann auch Text erkennen (OCR), sodass die PDF durchsuchbar wird.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    local remote="flathub"
    local application="com.naps2.Naps2"
    sudo flatpak install -y "$remote" "$application"
}
```

</details>

<a id="printer_xsane"></a>

### XSane installieren (Scanner)

- **Vorausgewählt:** ⬜ Nein
- **Datei:** [`printer_xsane.feature.sh`](../features/printer_xsane.feature.sh)

**Was passiert:** Installiert XSane, ein Scanprogramm mit vielen genauen Einstellungen (Auflösung, Farbkorrektur, Vorschaubereich, mehrseitige Scans und mehr). Praktisch, wenn die vorinstallierte Dokumentenerfassung zu wenige Möglichkeiten bietet.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    sudo apt-get install -y xsane
}
```

</details>

<a id="category-settings"></a>

## Einstellungen

| Funktion | Vorausgewählt |
|---|---|
| [Alt-Tab: Stil Bilderfluss (3D)](#settings_alttab-switcher_change-style-to-coverflow) | ✅ Ja |
| [Alt-Tab: Fenster aller Arbeitsflächen](#settings_alttab-switcher_show-all-workspaces) | ✅ Ja |
| [Alt-Tab: nur Fenster des aktuellen Bildschirms](#settings_alttab-switcher_show-current-monitor) | ✅ Ja |
| [Uhr: Wochentag und Datum anzeigen](#settings_applets_calendar_use-custom-format) | ✅ Ja |
| [Leiste: Papierkorb-Applet hinzufügen](#settings_applets_enable-trash) | ✅ Ja |
| [Menü: farbige Kategorie-Symbole](#settings_applets_menu_disable-symbolic-category-icons) | ✅ Ja |
| [Menü: Favoriten, Kürzliche u. a. ausblenden](#settings_applets_menu_hide-desktop-favorites-home-recents) | ✅ Ja |
| [Menü: Seitenleiste max. 500 px breit](#settings_applets_menu_set-sidebar-max-width-to-500) | ✅ Ja |
| [Leiste: Druckersymbol nur beim Drucken](#settings_applets_printers_show-printer-icon-when-printing) | ✅ Ja |
| [Leiste: „Schreibtisch anzeigen“ nach links](#settings_applets_show-desktop-to-left-side) | ✅ Ja |
| [Leiste: CPU-Temperatur-Applet hinzufügen](#settings_applets_temperature) | ✅ Ja |
| [Bluetooth: ausschalten](#settings_bluetooth_turn-off) | ✅ Ja |
| [Desktop Cube installieren (3D-Arbeitsflächen)](#settings_extensions_desktop-cube) | ⬜ Nein |
| [Nemo: „Löschen“ ohne Papierkorb ausblenden](#settings_nemo_disable-delete-command-that-bypasses-trash) | ✅ Ja |
| [Schreibtisch: Laufwerke nicht anzeigen](#settings_nemo_hide-mounted-drives-on-desktop) | ✅ Ja |
| [Nemo: Bildkonverter und Zusatzwerkzeuge](#settings_nemo_image-converter-and-additional-tools) | ✅ Ja |
| [Nemo: Knopf „Neuer Ordner“ in Werkzeugleiste](#settings_nemo_show-new-folder-icon-in-toolbar) | ✅ Ja |
| [Anwendungsverwaltung: unverifizierte Flatpaks](#settings_software-manager_allow-unverified-flatpaks) | ⬜ Nein |
| [Systemberichte: Timeshift-Hinweis ignorieren](#settings_system-information_ignore-timeshift-no-setup-report) | ✅ Ja |
| [Touchpad: aus, wenn Maus angeschlossen](#settings_touchpad_disable-when-mouse-connected) | ⬜ Nein |
| [Aktualisierungen: Symbol nur bei Bedarf](#settings_update-manager_hide-tray-icon) | ✅ Ja |
| [Aktualisierungen: Fenster danach verbergen](#settings_update-manager_hide-window-after-update) | ✅ Ja |
| [Aktualisierungen: Spalte „Größe“ anzeigen](#settings_update-manager_show-size-column) | ✅ Ja |
| [Aktualisierungen: nur Sicherheit/Kernel melden](#settings_update-manager_tracker-security-only) | ✅ Ja |
| [Fenster: breiterer Rand zum Größe ändern](#settings_windows_increase-draggable-border-width) | ✅ Ja |

<a id="settings_alttab-switcher_change-style-to-coverflow"></a>

### Alt-Tab: Stil Bilderfluss (3D)

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Systemeinstellungen → Fenster → Alt-Tab → Stil des Alt-Tab-Umschalters → Bilderfluss (3D)
- **Datei:** [`settings_alttab-switcher_change-style-to-coverflow.feature.sh`](../features/settings_alttab-switcher_change-style-to-coverflow.feature.sh)

**Was passiert:** Ändert das Aussehen des Fensterwechslers, der beim Drücken von Alt+Tab erscheint, auf „Bilderfluss (3D)“: Die offenen Fenster werden als große 3D-Vorschauen statt als kleine Symbole angezeigt.

![Systemeinstellungen → Fenster → Alt-Tab → Stil des Alt-Tab-Umschalters → Bilderfluss (3D)](screenshots/de/settings_alttab-switcher_change-style-to-coverflow.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    # INFO: The format "'coverflow'" or "'icons'" is important
    dconf write /org/cinnamon/alttab-switcher-style "'coverflow'"
}
```

</details>

<a id="settings_alttab-switcher_show-all-workspaces"></a>

### Alt-Tab: Fenster aller Arbeitsflächen

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Systemeinstellungen → Fenster → Alt-Tab → Fenster von allen Arbeitsflächen anzeigen
- **Datei:** [`settings_alttab-switcher_show-all-workspaces.feature.sh`](../features/settings_alttab-switcher_show-all-workspaces.feature.sh)

**Was passiert:** Alt+Tab zeigt auch Fenster an, die auf anderen Arbeitsflächen geöffnet sind, damit kein Fenster versehentlich auf einer Arbeitsfläche „verloren geht“.

![Systemeinstellungen → Fenster → Alt-Tab → Fenster von allen Arbeitsflächen anzeigen](screenshots/de/settings_alttab-switcher_show-all-workspaces.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    dconf write /org/cinnamon/alttab-switcher-show-all-workspaces true
}
```

</details>

<a id="settings_alttab-switcher_show-current-monitor"></a>

### Alt-Tab: nur Fenster des aktuellen Bildschirms

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Systemeinstellungen → Fenster → Alt-Tab → Fenster des aktuellen Bildschirms anzeigen
- **Datei:** [`settings_alttab-switcher_show-current-monitor.feature.sh`](../features/settings_alttab-switcher_show-current-monitor.feature.sh)

**Was passiert:** Bei mehreren Bildschirmen zeigt Alt+Tab nur die Fenster des Bildschirms an, auf dem man gerade arbeitet.

![Systemeinstellungen → Fenster → Alt-Tab → Fenster des aktuellen Bildschirms anzeigen](screenshots/de/settings_alttab-switcher_show-current-monitor.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    dconf write /org/cinnamon/alttab-switcher-show-current-monitor true
}
```

</details>

<a id="settings_applets_calendar_use-custom-format"></a>

### Uhr: Wochentag und Datum anzeigen

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Rechtsklick auf die Uhr in der Leiste → Einrichten… → Bildschirm → Ein eigenes Datumsformat verwenden / Datumsformat
- **Datei:** [`settings_applets_calendar_use-custom-format.feature.sh`](../features/settings_applets_calendar_use-custom-format.feature.sh)

**Was passiert:** Ändert die Uhr in der Leiste so, dass neben der Uhrzeit auch Wochentag und Datum angezeigt werden, im Format %a, %b %e, %H:%M (z. B. „Mo, Jan 1, 10:00“; die Namen richten sich nach der Systemsprache).

![Rechtsklick auf die Uhr in der Leiste → Einrichten… → Bildschirm → Ein eigenes Datumsformat verwenden / Datumsformat](screenshots/de/settings_applets_calendar_use-custom-format.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    CONFIG_DIR="${HOME}/.config/cinnamon/spices/calendar@cinnamon.org/"
    JSON=$(find "${CONFIG_DIR}" -maxdepth 1 -name "*.json" -type f | head -n1)
    jq '."custom-format".value="%a, %b %e, %H:%M"' $JSON | sponge "$JSON" # Mon, Jan 1, 10:00
    jq '."use-custom-format".value=true' $JSON | sponge "$JSON"
}
```

</details>

<a id="settings_applets_enable-trash"></a>

### Leiste: Papierkorb-Applet hinzufügen

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Systemeinstellungen → Applets → Papierkorb → + (Zur Leiste hinzufügen)
- **Datei:** [`settings_applets_enable-trash.feature.sh`](../features/settings_applets_enable-trash.feature.sh)

**Was passiert:** Fügt das Papierkorb-Applet auf der rechten Seite der Leiste hinzu. Es zeigt an, ob sich Dateien im Papierkorb befinden, öffnet ihn per Klick und kann ihn per Rechtsklick leeren.

![Systemeinstellungen → Applets → Papierkorb → + (Zur Leiste hinzufügen)](screenshots/de/settings_applets_enable-trash.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    local applet_name="trash@cinnamon.org"
    local applet_position=1
    local applet_zone=right

    local feature_dir
    local insert_helper
    feature_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
    insert_helper="$feature_dir/insert_menu_item.helper.sh"
    bash "$insert_helper" --item $applet_name --zone $applet_zone --position $applet_position
}
```

</details>

<a id="settings_applets_menu_disable-symbolic-category-icons"></a>

### Menü: farbige Kategorie-Symbole

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Rechtsklick auf das Menü in der Leiste → Einrichten… → Erscheinungsbild → Optionen → Symbolische Symbole für Kategorien verwenden (aus)
- **Datei:** [`settings_applets_menu_disable-symbolic-category-icons.feature.sh`](../features/settings_applets_menu_disable-symbolic-category-icons.feature.sh)

**Was passiert:** Die Kategorien im Startmenü (Büro, Internet, Grafik, …) werden mit farbigen Symbolen statt mit einfarbigen Sinnbild-Symbolen angezeigt, wodurch sie leichter zu erkennen sind.

![Rechtsklick auf das Menü in der Leiste → Einrichten… → Erscheinungsbild → Optionen → Symbolische Symbole für Kategorien verwenden (aus)](screenshots/de/settings_applets_menu_disable-symbolic-category-icons.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    CONFIG_DIR="${HOME}/.config/cinnamon/spices/menu@cinnamon.org/"
    JSON=$(find "${CONFIG_DIR}" -maxdepth 1 -name "*.json" -type f | head -n1)
    jq '."symbolic-category-icons".value=false' $JSON | sponge "$JSON"
}
```

</details>

<a id="settings_applets_menu_hide-desktop-favorites-home-recents"></a>

### Menü: Favoriten, Kürzliche u. a. ausblenden

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Rechtsklick auf das Menü in der Leiste → Einrichten… → Inhalt → Inhalt: Favoriten, Kürzliche (aus); Orte: Schreibtisch, Persönlicher Ordner (aus)
- **Datei:** [`settings_applets_menu_hide-desktop-favorites-home-recents.feature.sh`](../features/settings_applets_menu_hide-desktop-favorites-home-recents.feature.sh)

**Was passiert:** Entfernt die Kategorien „Favoriten“ und „Kürzliche“ (zuletzt geöffnete Dateien) sowie die Einträge „Schreibtisch“ und „Persönlicher Ordner“ aus den Orten in der Seitenleiste des Startmenüs, damit das Menü übersichtlich bleibt.

![Rechtsklick auf das Menü in der Leiste → Einrichten… → Inhalt → Inhalt: Favoriten, Kürzliche (aus); Orte: Schreibtisch, Persönlicher Ordner (aus)](screenshots/de/settings_applets_menu_hide-desktop-favorites-home-recents.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    CONFIG_DIR="${HOME}/.config/cinnamon/spices/menu@cinnamon.org/"
    JSON=$(find "${CONFIG_DIR}" -maxdepth 1 -name "*.json" -type f | head -n1)
    jq '."show-desktop".value=false | ."show-favorites".value=false | ."show-home".value=false | ."show-recents".value=false' "$JSON" | sponge "$JSON"
}
```

</details>

<a id="settings_applets_menu_set-sidebar-max-width-to-500"></a>

### Menü: Seitenleiste max. 500 px breit

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Rechtsklick auf das Menü in der Leiste → Einrichten… → Erscheinungsbild → Optionen → Maximale Seitenleistenbreite (px)
- **Datei:** [`settings_applets_menu_set-sidebar-max-width-to-500.feature.sh`](../features/settings_applets_menu_set-sidebar-max-width-to-500.feature.sh)

**Was passiert:** Setzt die maximale Breite der Seitenleiste im Startmenü auf 500 Pixel, damit lange Einträge nicht abgeschnitten werden.

![Rechtsklick auf das Menü in der Leiste → Einrichten… → Erscheinungsbild → Optionen → Maximale Seitenleistenbreite (px)](screenshots/de/settings_applets_menu_set-sidebar-max-width-to-500.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    CONFIG_DIR="${HOME}/.config/cinnamon/spices/menu@cinnamon.org/"
    JSON=$(find "${CONFIG_DIR}" -maxdepth 1 -name "*.json" -type f | head -n1)
    jq '."sidebar-max-width".value=500' $JSON | sponge "$JSON"
}
```

</details>

<a id="settings_applets_printers_show-printer-icon-when-printing"></a>

### Leiste: Druckersymbol nur beim Drucken

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Systemeinstellungen → Applets → Drucker → Einrichten → Druckersymbol anzeigen → Beim Drucken
- **Datei:** [`settings_applets_printers_show-printer-icon-when-printing.feature.sh`](../features/settings_applets_printers_show-printer-icon-when-printing.feature.sh)

**Was passiert:** Das Druckersymbol in der Leiste erscheint nur, während etwas gedruckt wird, statt immer sichtbar zu sein, sobald ein Drucker eingerichtet ist.

![Systemeinstellungen → Applets → Drucker → Einrichten → Druckersymbol anzeigen → Beim Drucken](screenshots/de/settings_applets_printers_show-printer-icon-when-printing.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    CONFIG_DIR="${HOME}/.config/cinnamon/spices/printers@cinnamon.org/"
    JSON=$(find "${CONFIG_DIR}" -maxdepth 1 -name "*.json" -type f | head -n1)
    jq '."show-icon".value="jobs"' $JSON | sponge "$JSON"
}
```

</details>

<a id="settings_applets_show-desktop-to-left-side"></a>

### Leiste: „Schreibtisch anzeigen“ nach links

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Rechtsklick auf die Leiste → Leistenbearbeitungsmodus → das Applet Eckleiste nach links ziehen
- **Datei:** [`settings_applets_show-desktop-to-left-side.feature.sh`](../features/settings_applets_show-desktop-to-left-side.feature.sh)

**Was passiert:** Verschiebt die Schaltfläche „Schreibtisch anzeigen“ (Applet Eckleiste, normalerweise ganz rechts in der Leiste) ganz nach links in der Leiste, neben das Menü.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    local applet_name="cornerbar@cinnamon.org"
    local applet_position=0
    local applet_zone=left

    local feature_dir
    local insert_helper
    feature_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
    insert_helper="$feature_dir/insert_menu_item.helper.sh"
    bash "$insert_helper" --item $applet_name --zone $applet_zone --position $applet_position --move
}
```

</details>

<a id="settings_applets_temperature"></a>

### Leiste: CPU-Temperatur-Applet hinzufügen

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Systemeinstellungen → Applets → Herunterladen → Temperature → installieren, dann + (Zur Leiste hinzufügen)
- **Datei:** [`settings_applets_temperature.feature.sh`](../features/settings_applets_temperature.feature.sh)

**Was passiert:** Lädt das Applet „Temperature“ (temperature@fevimu) von Cinnamon Spices herunter und fügt es auf der rechten Seite der Leiste hinzu. Es zeigt die CPU-Temperatur an.

![Systemeinstellungen → Applets → Herunterladen → Temperature → installieren, dann + (Zur Leiste hinzufügen)](screenshots/de/settings_applets_temperature.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    local applets_dir="$HOME/.local/share/cinnamon/applets"
    local applet_name="temperature@fevimu"
    local applet_dir="$applets_dir/$applet_name"
    local applet_zip_url="https://cinnamon-spices.linuxmint.com/files/applets/temperature@fevimu.zip"
    local tmp_zip

    if [ -d "$applet_dir" ]; then
        echo "[SKIP] Temperature applet already installed: $applet_dir"
    else
        mkdir -p "$applets_dir"
        tmp_zip=$(mktemp --suffix=".zip")

        wget -O "$tmp_zip" "$applet_zip_url"
        unzip "$tmp_zip" -d "$applets_dir"
        rm -f "$tmp_zip"
    fi

    local applet_position=1
    local applet_zone=right

    local feature_dir
    local insert_helper
    feature_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
    insert_helper="$feature_dir/insert_menu_item.helper.sh"
    bash "$insert_helper" --item $applet_name --zone $applet_zone --position $applet_position
}
```

</details>

<a id="settings_bluetooth_turn-off"></a>

### Bluetooth: ausschalten

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Bluetooth-Symbol in der Leiste → Bluetooth ausschalten (oder die Bluetooth-Verwaltung)
- **Datei:** [`settings_bluetooth_turn-off.feature.sh`](../features/settings_bluetooth_turn-off.feature.sh)

**Was passiert:** Schaltet Bluetooth aus (rfkill block). Das spart Energie und verhindert ungewollte Verbindungen; es kann jederzeit wieder eingeschaltet werden.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    sudo rfkill block bluetooth
}
```

</details>

<a id="settings_extensions_desktop-cube"></a>

### Desktop Cube installieren (3D-Arbeitsflächen)

- **Vorausgewählt:** ⬜ Nein
- **In der Oberfläche:** Systemeinstellungen → Erweiterungen → Herunterladen → Desktop Cube → installieren, dann +
- **Datei:** [`settings_extensions_desktop-cube.feature.sh`](../features/settings_extensions_desktop-cube.feature.sh)

**Was passiert:** Lädt die Erweiterung „Desktop Cube“ (DesktopCube@yare) von Cinnamon Spices herunter und aktiviert sie. Der Wechsel zwischen Arbeitsflächen wird dann als drehender 3D-Würfel dargestellt.

![Systemeinstellungen → Erweiterungen → Herunterladen → Desktop Cube → installieren, dann +](screenshots/de/settings_extensions_desktop-cube.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    local extensions_dir="$HOME/.local/share/cinnamon/extensions"
    local extension_name="DesktopCube@yare"
    local extension_dir="$extensions_dir/$extension_name"
    local extension_zip_url="https://cinnamon-spices.linuxmint.com/files/extensions/DesktopCube@yare.zip"
    local tmp_zip

    if [ -d "$extension_dir" ]; then
        echo "[SKIP] DesktopCube extension already installed: $extension_dir"
    else
        mkdir -p "$extensions_dir"
        tmp_zip=$(mktemp --suffix=".zip")

        wget -O "$tmp_zip" "$extension_zip_url"
        unzip "$tmp_zip" -d "$extensions_dir"
        rm -f "$tmp_zip"
    fi

    local feature_dir
    local insert_helper
    feature_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
    insert_helper="$feature_dir/insert_item_into_list.helper.sh"
    bash "$insert_helper" --key /org/cinnamon/enabled-extensions --item "$extension_name"
}
```

</details>

<a id="settings_nemo_disable-delete-command-that-bypasses-trash"></a>

### Nemo: „Löschen“ ohne Papierkorb ausblenden

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Dateien (Nemo) → Bearbeiten → Einstellungen → Verhalten → Papierkorb → Einen Löschbefehl bereitstellen, der den Papierkorb umgeht (aus)
- **Datei:** [`settings_nemo_disable-delete-command-that-bypasses-trash.feature.sh`](../features/settings_nemo_disable-delete-command-that-bypasses-trash.feature.sh)

**Was passiert:** Entfernt den Eintrag „Löschen“ (endgültig löschen ohne Papierkorb) aus dem Rechtsklick-Menü der Dateiverwaltung. Dateien können dann nur in den Papierkorb verschoben werden, sodass nichts versehentlich verloren geht.

![Dateien (Nemo) → Bearbeiten → Einstellungen → Verhalten → Papierkorb → Einen Löschbefehl bereitstellen, der den Papierkorb umgeht (aus)](screenshots/de/settings_nemo_disable-delete-command-that-bypasses-trash.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    dconf write /org/nemo/preferences/enable-delete false
}
```

</details>

<a id="settings_nemo_hide-mounted-drives-on-desktop"></a>

### Schreibtisch: Laufwerke nicht anzeigen

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Systemeinstellungen → Schreibtisch → Schreibtischsymbole → Eingehängte Geräte (aus)
- **Datei:** [`settings_nemo_hide-mounted-drives-on-desktop.feature.sh`](../features/settings_nemo_hide-mounted-drives-on-desktop.feature.sh)

**Was passiert:** Eingehängte Laufwerke (USB-Sticks, externe Festplatten, andere Partitionen) werden nicht mehr als Symbole auf dem Schreibtisch angezeigt. In der Dateiverwaltung sind sie weiterhin erreichbar.

![Systemeinstellungen → Schreibtisch → Schreibtischsymbole → Eingehängte Geräte (aus)](screenshots/de/settings_nemo_hide-mounted-drives-on-desktop.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    dconf write /org/nemo/desktop/volumes-visible false
}
```

</details>

<a id="settings_nemo_image-converter-and-additional-tools"></a>

### Nemo: Bildkonverter und Zusatzwerkzeuge

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Dateien (Nemo) → Bearbeiten → Plugins (Erweiterungen und Aktionen ein-/ausschalten)
- **Datei:** [`settings_nemo_image-converter-and-additional-tools.feature.sh`](../features/settings_nemo_image-converter-and-additional-tools.feature.sh)

**Was passiert:** Installiert Bild-Zusatzfunktionen für die Dateiverwaltung: nemo-image-converter (Rechtsklick auf Bilder → Größe ändern oder drehen) und die Nemo-Aktion „Convert Image Format“ von Cinnamon Spices (Bilder zwischen Formaten wie JPG, PNG, WebP, HEIC, PDF umwandeln) samt Hilfsprogrammen. Beides wird anschließend in Nemo aktiviert. Optional (standardmäßig aus, NEMO_INSTALL_SIMPLYCONVERTFILE) kann zusätzlich SimplyConvertFile installiert werden.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    # nemo-image-converter (Nemo extension: resize/rotate images)
    local -a nemo_image_converter_pkgs=(
        nemo-image-converter
    )

    # SimplyConvertFile (app + recommended dependencies)
    # https://thigschuch.github.io/SimplyConvertFile/getting-started/dependencies
    # Not included: libreoffice (preinstalled on Mint), calibre (large)
    local -a simplyconvertfile_pkgs=(
        simplyconvertfile
        imagemagick ffmpeg pandoc poppler-utils
        p7zip-full rar genisoimage rpm2cpio cpio lzop xz-utils
    )

    # Convert Image Format action (core + optional dependencies)
    # https://cinnamon-spices.linuxmint.com/actions/view/42
    # xenity comes from the Linux Mint "backport" repository component
    local -a convert_image_format_pkgs=(
        xenity libnotify-bin imagemagick poppler-utils img2pdf file findutils coreutils gzip
        libjxl-tools libavif-bin libheif-examples libheif1 libopenjp2-7 librsvg2-bin
        inkscape potrace ghostscript libavif-gdk-pixbuf heif-gdk-pixbuf
    )

    # Download and unpack a Nemo action from Cinnamon Spices (skipped if present)
    install_nemo_action() {
        local uuid="$1"
        local actions_dir="$HOME/.local/share/nemo/actions"
        local zip_url="https://cinnamon-spices.linuxmint.com/files/actions/${uuid}.zip"
        local tmp_zip

        if [ -d "$actions_dir/$uuid" ]; then
            echo "[SKIP] Nemo action already installed: $uuid"
            return 0
        fi

        mkdir -p "$actions_dir"
        tmp_zip=$(mktemp --suffix=".zip")
        if ! wget -q -O "$tmp_zip" "$zip_url" || ! unzip -o -q "$tmp_zip" -d "$actions_dir"; then
            rm -f "$tmp_zip"
            echo "Error: could not install Nemo action $uuid" >&2
            return 1
        fi
        rm -f "$tmp_zip"
    }

    # Remove only the given entries from a dconf string list, keep all others
    remove_from_dconf_list() {
        local key="$1"
        shift
        local value item
        value=$(dconf read "$key")
        value="${value#@as }"
        for item in "$@"; do
            value="${value//"'$item', "/}"
            value="${value//", '$item'"/}"
            value="${value//"'$item'"/}"
        done
        if [ -z "$value" ] || [ "$value" = "[]" ]; then
            value="@as []"
        fi
        dconf write "$key" "$value"
    }

    local -a packages=(
        "${nemo_image_converter_pkgs[@]}"
        "${convert_image_format_pkgs[@]}"
    )
    local -a actions=(
        "convert-image-format@el-amine-404"
    )

    if [ "$NEMO_INSTALL_SIMPLYCONVERTFILE" = "true" ]; then
        # SimplyConvertFile apt repository (safe to run again)
        curl -fsSL https://thigschuch.github.io/SimplyConvertFile/gpg.key \
            | sudo gpg --dearmor --yes -o /usr/share/keyrings/simplyconvertfile.gpg || return 1
        echo "deb [signed-by=/usr/share/keyrings/simplyconvertfile.gpg] https://thigschuch.github.io/SimplyConvertFile/ stable main" \
            | sudo tee /etc/apt/sources.list.d/simplyconvertfile.list >/dev/null || return 1

        packages+=("${simplyconvertfile_pkgs[@]}")
        actions+=("simplyconvertfile@thigschuch")
    fi

    sudo apt-get update || return 1
    sudo apt-get install -y "${packages[@]}" || return 1

    local action
    for action in "${actions[@]}"; do
        install_nemo_action "$action" || return 1
    done

    # Enable the extension and actions in case they were disabled
    remove_from_dconf_list /org/nemo/plugins/disabled-extensions NemoImageConverter
    remove_from_dconf_list /org/nemo/plugins/disabled-actions "${actions[@]/%/.nemo_action}"
}
```

</details>

<a id="settings_nemo_show-new-folder-icon-in-toolbar"></a>

### Nemo: Knopf „Neuer Ordner“ in Werkzeugleiste

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Dateien (Nemo) → Bearbeiten → Einstellungen → Werkzeugleiste → Sichtbare Knöpfe → Neuer Ordner
- **Datei:** [`settings_nemo_show-new-folder-icon-in-toolbar.feature.sh`](../features/settings_nemo_show-new-folder-icon-in-toolbar.feature.sh)

**Was passiert:** Zeigt in der Werkzeugleiste der Dateiverwaltung einen Knopf „Neuer Ordner“, sodass Ordner mit einem Klick angelegt werden können.

![Dateien (Nemo) → Bearbeiten → Einstellungen → Werkzeugleiste → Sichtbare Knöpfe → Neuer Ordner](screenshots/de/settings_nemo_show-new-folder-icon-in-toolbar.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    dconf write /org/nemo/preferences/show-new-folder-icon-toolbar true
}
```

</details>

<a id="settings_software-manager_allow-unverified-flatpaks"></a>

### Anwendungsverwaltung: unverifizierte Flatpaks

- **Vorausgewählt:** ⬜ Nein
- **In der Oberfläche:** Anwendungsverwaltung → Menü (☰) → Einstellungen → Flatpaks → Nicht verifizierte Flatpaks anzeigen (nicht empfohlen)
- **Datei:** [`settings_software-manager_allow-unverified-flatpaks.feature.sh`](../features/settings_software-manager_allow-unverified-flatpaks.feature.sh)

**Was passiert:** Zeigt in der Anwendungsverwaltung auch Flatpak-Programme an, die nicht vom ursprünglichen Entwickler veröffentlicht wurden (nicht verifiziert). Nicht empfohlen, da die Herkunft dieser Pakete nicht bestätigt ist.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    dconf write /com/linuxmint/install/allow-unverified-flatpaks true
}
```

</details>

<a id="settings_system-information_ignore-timeshift-no-setup-report"></a>

### Systemberichte: Timeshift-Hinweis ignorieren

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Systemberichte → Bericht „Das Systemwiederherstellungsprogramm einrichten“ auswählen → Diesen Bericht ignorieren
- **Datei:** [`settings_system-information_ignore-timeshift-no-setup-report.feature.sh`](../features/settings_system-information_ignore-timeshift-no-setup-report.feature.sh)

**Was passiert:** Blendet den Systembericht „Das Systemwiederherstellungsprogramm einrichten“ (Timeshift nicht eingerichtet) aus, sodass dafür kein Warnsymbol in der Leiste erscheint. Das Leistensymbol der Systemberichte wird neu gestartet, damit die Warnung sofort verschwindet. Bereits ignorierte Berichte bleiben ignoriert.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    local report="timeshift-no-setup"
    local current new_list

    # Add the report to the ignore list (keep reports that are already ignored)
    current=$(gsettings get com.linuxmint.report ignored-reports)
    new_list=$(python3 -c '
import ast, sys
current, report = sys.argv[1], sys.argv[2]
items = ast.literal_eval(current.replace("@as ", "", 1))
if report not in items:
    items.append(report)
print("[" + ", ".join(repr(i) for i in items) + "]")
' "$current" "$report") || return 1
    gsettings set com.linuxmint.report ignored-reports "$new_list"

    # The tray reads the list only at startup (and on its periodic refresh),
    # so restart it to remove the warning icon right away.
    if pgrep -x mintreport-tray >/dev/null || pgrep -f mintreport/tray.py >/dev/null; then
        pkill -x mintreport-tray
        pkill -f mintreport/tray.py
        sleep 1
        setsid -f mintreport-tray >/dev/null 2>&1 </dev/null
    fi
}
```

</details>

<a id="settings_touchpad_disable-when-mouse-connected"></a>

### Touchpad: aus, wenn Maus angeschlossen

- **Vorausgewählt:** ⬜ Nein
- **In der Oberfläche:** Systemeinstellungen → Maus und Touchpad → Touchpad → Touchpad ist → Deaktiviert, wenn eine Maus angeschlossen ist
- **Datei:** [`settings_touchpad_disable-when-mouse-connected.feature.sh`](../features/settings_touchpad_disable-when-mouse-connected.feature.sh)

**Was passiert:** Schaltet das Touchpad des Laptops automatisch ab, solange eine externe Maus angeschlossen ist, damit der Mauszeiger beim versehentlichen Berühren während des Tippens nicht springt.

![Systemeinstellungen → Maus und Touchpad → Touchpad → Touchpad ist → Deaktiviert, wenn eine Maus angeschlossen ist](screenshots/de/settings_touchpad_disable-when-mouse-connected.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    dconf write /org/cinnamon/desktop/peripherals/touchpad/send-events "'disabled-on-external-mouse'"
}
```

</details>

<a id="settings_update-manager_hide-tray-icon"></a>

### Aktualisierungen: Symbol nur bei Bedarf

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Aktualisierungsverwaltung → Bearbeiten → Einstellungen → Optionen → Oberfläche → Das Systemleistensymbol nur anzeigen, wenn Aktualisierungen verfügbar sind oder im Falle eines Fehlers
- **Datei:** [`settings_update-manager_hide-tray-icon.feature.sh`](../features/settings_update-manager_hide-tray-icon.feature.sh)

**Was passiert:** Das Symbol der Aktualisierungsverwaltung in der Leiste erscheint nur, wenn Aktualisierungen verfügbar sind (oder bei Fehlern), statt immer sichtbar zu sein.

![Aktualisierungsverwaltung → Bearbeiten → Einstellungen → Optionen → Oberfläche → Das Systemleistensymbol nur anzeigen, wenn Aktualisierungen verfügbar sind oder im Falle eines Fehlers](screenshots/de/settings_update-manager_hide-tray-icon.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    dconf write /com/linuxmint/updates/hide-systray true
}
```

</details>

<a id="settings_update-manager_hide-window-after-update"></a>

### Aktualisierungen: Fenster danach verbergen

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Aktualisierungsverwaltung → Bearbeiten → Einstellungen → Optionen → Oberfläche → Nach dem Anwenden der Aktualisierungen die Aktualisierungsverwaltung verbergen
- **Datei:** [`settings_update-manager_hide-window-after-update.feature.sh`](../features/settings_update-manager_hide-window-after-update.feature.sh)

**Was passiert:** Das Fenster der Aktualisierungsverwaltung wird nach dem Installieren der Aktualisierungen automatisch geschlossen.

![Aktualisierungsverwaltung → Bearbeiten → Einstellungen → Optionen → Oberfläche → Nach dem Anwenden der Aktualisierungen die Aktualisierungsverwaltung verbergen](screenshots/de/settings_update-manager_hide-window-after-update.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    dconf write /com/linuxmint/updates/hide-window-after-update true
}
```

</details>

<a id="settings_update-manager_show-size-column"></a>

### Aktualisierungen: Spalte „Größe“ anzeigen

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Aktualisierungsverwaltung → Ansicht → Sichtbare Spalten → Größe
- **Datei:** [`settings_update-manager_show-size-column.feature.sh`](../features/settings_update-manager_show-size-column.feature.sh)

**Was passiert:** Zeigt in der Aktualisierungsverwaltung eine zusätzliche Spalte mit der Downloadgröße jeder Aktualisierung an.

![Aktualisierungsverwaltung → Ansicht → Sichtbare Spalten → Größe](screenshots/de/settings_update-manager_show-size-column.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    dconf write /com/linuxmint/updates/show-size-column true
}
```

</details>

<a id="settings_update-manager_tracker-security-only"></a>

### Aktualisierungen: nur Sicherheit/Kernel melden

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Aktualisierungsverwaltung → Bearbeiten → Einstellungen → Optionen → Benachrichtigungen → Nur Benachrichtigungen für Sicherheits- und Kernel-Aktualisierungen anzeigen
- **Datei:** [`settings_update-manager_tracker-security-only.feature.sh`](../features/settings_update-manager_tracker-security-only.feature.sh)

**Was passiert:** Die Aktualisierungsverwaltung zeigt nur bei wichtigen Sicherheits- und Kernel-Aktualisierungen eine Benachrichtigung an, nicht bei jeder normalen Aktualisierung.

![Aktualisierungsverwaltung → Bearbeiten → Einstellungen → Optionen → Benachrichtigungen → Nur Benachrichtigungen für Sicherheits- und Kernel-Aktualisierungen anzeigen](screenshots/de/settings_update-manager_tracker-security-only.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    dconf write /com/linuxmint/updates/tracker-security-only true
}
```

</details>

<a id="settings_windows_increase-draggable-border-width"></a>

### Fenster: breiterer Rand zum Größe ändern

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Systemeinstellungen → Fenster → Verhalten → Fenster bewegen und Größe ändern → Breite der ziehbaren Ränder
- **Datei:** [`settings_windows_increase-draggable-border-width.feature.sh`](../features/settings_windows_increase-draggable-border-width.feature.sh)

**Was passiert:** Macht den unsichtbaren Rand um Fenster breiter (13 Pixel), damit man den Fensterrand zum Ändern der Größe leichter mit der Maus greifen kann.

![Systemeinstellungen → Fenster → Verhalten → Fenster bewegen und Größe ändern → Breite der ziehbaren Ränder](screenshots/de/settings_windows_increase-draggable-border-width.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    local border_width=13
    dconf write /org/cinnamon/muffin/draggable-border-width $border_width
}
```

</details>

<a id="category-software"></a>

## Software

| Funktion | Vorausgewählt |
|---|---|
| [K3b installieren (CDs/DVDs brennen)](#software_cd-dvd-burning) | ⬜ Nein |
| [GParted installieren (Partitionen)](#software_gparted) | ⬜ Nein |
| [Okular installieren (PDF-Betrachter)](#software_okular) | ✅ Ja |
| [ONLYOFFICE installieren](#software_onlyoffice) | ⬜ Nein |
| [XnView MP installieren (Bildbetrachter)](#software_xnview_mp) | ✅ Ja |

<a id="software_cd-dvd-burning"></a>

### K3b installieren (CDs/DVDs brennen)

- **Vorausgewählt:** ⬜ Nein
- **Datei:** [`software_cd-dvd-burning.feature.sh`](../features/software_cd-dvd-burning.feature.sh)

**Was passiert:** Installiert K3b, ein Programm zum Brennen von CDs und DVDs (Daten-CDs, Audio-CDs, ISO-Abbilder) und zum Kopieren von Datenträgern.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    sudo apt-get install -y k3b
}
```

</details>

<a id="software_gparted"></a>

### GParted installieren (Partitionen)

- **Vorausgewählt:** ⬜ Nein
- **Datei:** [`software_gparted.feature.sh`](../features/software_gparted.feature.sh)

**Was passiert:** Installiert GParted, ein Programm zum Anzeigen und Ändern von Partitionen auf Festplatten und USB-Sticks (anlegen, Größe ändern, formatieren). Mit Vorsicht verwenden, falsche Änderungen können Daten löschen.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    sudo apt-get install -y gparted
}
```

</details>

<a id="software_okular"></a>

### Okular installieren (PDF-Betrachter)

- **Vorausgewählt:** ✅ Ja
- **Datei:** [`software_okular.feature.sh`](../features/software_okular.feature.sh)

**Was passiert:** Installiert Okular, ein Anzeigeprogramm für PDF- und andere Dokumente. Damit lassen sich auch Notizen und Markierungen in PDFs einfügen und PDF-Formulare ausfüllen.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    sudo apt-get install -y okular
}
```

</details>

<a id="software_onlyoffice"></a>

### ONLYOFFICE installieren

- **Vorausgewählt:** ⬜ Nein
- **Datei:** [`software_onlyoffice.feature.sh`](../features/software_onlyoffice.feature.sh)

**Was passiert:** Installiert ONLYOFFICE Desktop Editors von Flathub, ein Büroprogramm, das in Aussehen und Dateikompatibilität Microsoft Office sehr nahe kommt.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    local remote="flathub"
    local application="org.onlyoffice.desktopeditors"
    sudo flatpak install -y "$remote" "$application"
}
```

</details>

<a id="software_xnview_mp"></a>

### XnView MP installieren (Bildbetrachter)

- **Vorausgewählt:** ✅ Ja
- **Datei:** [`software_xnview_mp.feature.sh`](../features/software_xnview_mp.feature.sh)

**Was passiert:** Installiert XnView MP von Flathub, ein Bildbetrachter und -verwaltungsprogramm, das Bilder auch umwandeln und stapelweise bearbeiten kann (für private Nutzung kostenlos).

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    local remote="flathub"
    local application="com.xnview.XnViewMP"
    sudo flatpak install -y "$remote" "$application"
}
```

</details>

<a id="category-support"></a>

## Support

| Funktion | Vorausgewählt |
|---|---|
| [Hilfe-Verknüpfungen auf dem Schreibtisch anlegen](#desktop-shortcuts) | ✅ Ja |

<a id="desktop-shortcuts"></a>

### Hilfe-Verknüpfungen auf dem Schreibtisch anlegen

- **Vorausgewählt:** ✅ Ja
- **Datei:** [`desktop-shortcuts.feature.sh`](../features/desktop-shortcuts.feature.sh)

**Was passiert:** Kopiert Hilfematerial auf den Schreibtisch: den Ordner „Erste Hilfe“ mit PDF-Anleitungen (LibreOffice, Themen rund um Linux Mint) und den Ordner „Hilfe bei Fragen“ mit Links zum Linux Café Ebersbach, zur LinuxGuides-Community, zum deutschen Linux-Mint-Forum und zum ubuntuusers-Forum. Gleichnamige vorhandene Dateien werden überschrieben.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    local feature_dir desktop_dir
    feature_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

    desktop_dir=$(xdg-user-dir DESKTOP 2>/dev/null)
    # xdg-user-dir returns $HOME when DESKTOP is unset -> fall back to ~/Desktop
    if [ -z "$desktop_dir" ] || [ "$desktop_dir" = "$HOME" ]; then
        desktop_dir="$HOME/Desktop"
    fi

    mkdir -p "$desktop_dir"
    cp -rf "$feature_dir/desktop/." "$desktop_dir/"
}
```

</details>

<a id="category-wallpaper"></a>

## Hintergrundbilder

| Funktion | Vorausgewählt |
|---|---|
| [Alle Linux-Mint-Hintergrundbilder installieren](#mint-backgrounds) | ⬜ Nein |
| [mitmacherei-Hintergrundbilder einrichten](#mitmacherei-backgrounds) | ✅ Ja |

<a id="mint-backgrounds"></a>

### Alle Linux-Mint-Hintergrundbilder installieren

- **Vorausgewählt:** ⬜ Nein
- **In der Oberfläche:** Systemeinstellungen → Hintergrundbilder
- **Datei:** [`mint-backgrounds.feature.sh`](../features/mint-backgrounds.feature.sh)

**Was passiert:** Installiert die Hintergrundbild-Sammlungen aller Linux-Mint-Versionen (alle mint-backgrounds-*-Pakete). Sie können danach als Schreibtischhintergrund ausgewählt werden.

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    sudo apt-get install -y mint-backgrounds-*
}
```

</details>

<a id="mitmacherei-backgrounds"></a>

### mitmacherei-Hintergrundbilder einrichten

- **Vorausgewählt:** ✅ Ja
- **In der Oberfläche:** Systemeinstellungen → Hintergrundbilder → mitmacherei
- **Datei:** [`mitmacherei-backgrounds.feature.sh`](../features/mitmacherei-backgrounds.feature.sh)

**Was passiert:** Kopiert die mitmacherei-Hintergrundbilder nach /usr/share/backgrounds/mitmacherei, meldet sie als Hintergrundbild-Sammlung an und setzt mitmacherei11.jpg als aktuellen Schreibtischhintergrund.

![Systemeinstellungen → Hintergrundbilder → mitmacherei](screenshots/de/mitmacherei-backgrounds.png)

<details>
<summary>Ausgeführte Befehle</summary>

```bash
run_feature() {
    local feature_dir
    feature_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
    sudo cp -rf $feature_dir/mitmacherei-backgrounds/mitmacherei /usr/share/backgrounds/
    sudo cp -f $feature_dir/mitmacherei-backgrounds/mitmacherei.xml /usr/share/cinnamon-background-properties/

    # Set default wallpaper
    local default_wallpaper="file:///usr/share/backgrounds/mitmacherei/mitmacherei11.jpg"
    dconf write /org/cinnamon/desktop/background/picture-uri "'$default_wallpaper'"
}
```

</details>

