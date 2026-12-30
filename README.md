# SEC EDGAR Brick demo

This standalone project is reserved for a future tutorial on how to follow an offline filing from the list to its details.
The starter prints a short introduction and usage. It has no interactive screen,
service connection, credentials or sibling checkout requirements.

Use the [existing filing browser and plain summary](https://github.com/black-belt-badger/sec-edgar-demo)
for the current release. This project has no scheduled release.

## Design research

[Finding the right EDGAR filing with fewer keys](docs/filing-ergonomics.md) compares
keyboard workflows, records what the existing browser shows at different terminal
sizes and proposes a single-list preview. The [field test](docs/filing-field-test.md)
uses synthetic filings to check whether readers can distinguish an original
from an amendment and hand over the right reference.

[Mockup languages for display and input](docs/mockup-languages.md) compares
terminal and GUI notations. The [worked example](docs/mockups/README.md)
shows the same filing at three widths and replays how a key changes meaning
when a field has focus. The design tools are optional and separate from Stack.

## Run locally

Use Stack 3.11.1 with LTS 24.67 and GHC 9.10.3. The first build may download
the toolchain. The executable runs offline.

```sh
stack build
stack exec sec-edgar-brick-demo -- --help
bash ci/verify.sh
```

The check runs the installed executable from an empty directory, compares the
default and help output, checks rejection of an unknown argument and builds
a source distribution. Edit `package.yaml` and commit the regenerated Cabal
file and Stack lock alongside it.
