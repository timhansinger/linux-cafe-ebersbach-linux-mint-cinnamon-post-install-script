# linux-cafe-ebersbach-linux-mint-cinnamon-post-install-script

A post install script for Linux Mint Cinnamon to set specific system settings and install specific applications

To run the post install script execute:

```bash
./run.sh

# Dry-run:
# ./run.sh --dry-run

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

These files are generated from the feature files. After adding or changing a feature run:

```bash
./generate-docs.sh

# Only check that every feature is documented and docs/ is up to date:
# ./generate-docs.sh --check
```

When creating a new feature, add these fields below `FEATURE_DEFAULT`
(`FEATURE_GUI_*` only if the setting can also be changed in the GUI):

```bash
FEATURE_DOC_EN="What the feature does, in English"
FEATURE_DOC_DE="Was die Funktion bewirkt, auf Deutsch"
FEATURE_GUI_EN="System Settings → Windows → ..."
FEATURE_GUI_DE="Systemeinstellungen → Fenster → ..."
```
