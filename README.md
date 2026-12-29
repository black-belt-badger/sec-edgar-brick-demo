# SEC EDGAR Brick demo

This standalone project is reserved for a future tutorial on how to follow an offline filing from the list to its details.
The starter prints a short introduction and usage. It has no interactive screen,
service connection, credentials or sibling checkout requirements.

Use the [existing filing browser and plain summary](https://github.com/black-belt-badger/sec-edgar-demo)
for the current release. This project has no scheduled release.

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
