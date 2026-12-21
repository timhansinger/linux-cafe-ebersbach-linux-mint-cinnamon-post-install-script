# linux-cafe-ebersbach-linux-mint-cinnamon-post-install-script

A post install script for Linux Mint Cinnamon to set specific system settings and install specific applications

To run the post install script execute:

```bash
./run.sh

# Dry-run:
# ./run.sh --dry-run

# The menu is shown in German if the system language is German, otherwise in
# English. To choose the language yourself:
# ./run.sh --lang de

# Show the help:
# ./run.sh --help
```

During development to just test a specific feature:

```bash
bash -c '. "./features/software_okular.feature.sh" && run_feature'
```

## Documentation

An explanation of every feature (what it does, where the setting is in the GUI and
whether it is preselected) is available in
[English](docs/FEATURES.en.md) and [German](docs/FEATURES.de.md).
For printing or handing out there are two PDFs per language (without the executed commands):

- detailed, one feature per row with the whole screenshot:
  [English](docs/FEATURES.en.pdf), [German](docs/FEATURES.de.pdf)
- short overview (about 6 pages) with the default selection on page 1 and small screenshots:
  [English](docs/FEATURES-OVERVIEW.en.pdf), [German](docs/FEATURES-OVERVIEW.de.pdf)

These files are generated from the feature files. After adding or changing a feature run:

```bash
./generate-docs.sh

# Only check that every feature is documented and docs/ is up to date:
# ./generate-docs.sh --check
# Only the Markdown, no PDFs:
# ./generate-docs.sh --no-print
```

The PDFs need WeasyPrint and ImageMagick (`sudo apt-get install -y weasyprint imagemagick`);
without them only the Markdown is written. The layout of both PDFs is in `docs/overview.css`,
the logo in `docs/assets/mitmacherei-logo.png`.

When creating a new feature, add a short title below `FEATURE_DESC`. It is shown in
the `run.sh` menu and in the docs, so keep it at 50 characters or less (form "Area: action"):

```bash
FEATURE_TITLE_EN="Nemo: 'New folder' button in the toolbar"
FEATURE_TITLE_DE="Nemo: Knopf „Neuer Ordner“ in Werkzeugleiste"
```

and these fields below `FEATURE_DEFAULT`
(`FEATURE_GUI_*` only if the setting can also be changed in the GUI):

```bash
FEATURE_DOC_EN="What the feature does, in English"
FEATURE_DOC_DE="Was die Funktion bewirkt, auf Deutsch"
FEATURE_GUI_EN="System Settings → Windows → ..."
FEATURE_GUI_DE="Systemeinstellungen → Fenster → ..."
```

### Screenshots

The docs can show a screenshot of each settings dialog with the changed option framed in red.
They are created by `capture-screenshots.py`, which has to run inside a Linux Mint Cinnamon
(X11) session, ideally on a test machine **after** `./run.sh`, so the new values are visible:

```bash
sudo apt-get install -y python3-pyatspi imagemagick
./capture-screenshots.py            # all features, English + German
./capture-screenshots.py --only settings_windows_increase-draggable-border-width --lang de
./generate-docs.sh                  # embeds docs/screenshots/<lang>/<feature-id>.png
```

Which dialog to open and which option to frame is defined per feature with
`FEATURE_SHOT_CMD`, `FEATURE_SHOT_PRE` (optional), `FEATURE_SHOT_STEPS_EN/DE` (labels to click
first, separated by `|`), `FEATURE_SHOT_TARGET_EN/DE` (several options separated by `|`) and
optionally `FEATURE_SHOT_SEARCH_EN/DE`
(text typed into the dialog's search field first, for long lists). If the script cannot find an
option, it saves an unmarked screenshot and lists it at the end; frame the option by hand
(e.g. with Flameshot) and save it as `docs/screenshots/<lang>/<feature-id>.png`.
