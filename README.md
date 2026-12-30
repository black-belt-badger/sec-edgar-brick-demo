# SEC EDGAR Brick demo

Build the demo and regenerate its four design artifacts with `make build`. The generator and terminal player use the same pinned revision of [tui-mockup-kit](https://github.com/black-belt-badger/tui-mockup-kit). Each demo owns its Haskell design and acceptance tests. Playback uses the checked-in bundle.
The [shared generator comparison](https://github.com/black-belt-badger/tui-mockup-kit/blob/ab6fd38219fd9ff272871708d57ed805bea7ee96/README.md#comparison-at-extraction) records which Studio and SCXML rules the kit owns. Filing comparisons, Find and selection history live in this demo.

This standalone project is reserved for a future tutorial on how to follow an offline filing from the list to its details.
The Haskell starter prints a short introduction and usage. It has no interactive screen,
service connection, credentials or sibling checkout requirements.

Use the [existing filing browser and plain summary](https://github.com/black-belt-badger/sec-edgar-demo)
for the current release. This project has no scheduled release.

## Play the mockup

The optional terminal prototype uses four synthetic filings. It runs
independently of the Haskell starter. First setup needs Git, Node.js 22.12+
with npm and network access to fetch the pinned tools. Play is offline.

```sh
bash mockup/setup.sh    # once per checkout
./play --generated      # Haskell-derived screens, behavior and help
./play --generated --mono
./play                  # original hand-authored comparison
./play --generated --check
# If both checkouts are siblings, the same installation can play the chat
./play --manifest ../ollama-brick-demo/docs/generated/bindings.json
```

The [generated guide](docs/generated/guide.md) is available from
`./play --generated --help`. The outputs are checked in. You only need
GHC to change and regenerate them. Setup installs the pinned interpreter
inside `mockup/` and builds TUI Studio there.

The [binding manifest](docs/binding-manifest.md) is the fourth generated
file. It tells the shared player how to route keys and fill layouts for
each active chart state. Both demos run with the same JavaScript.

Start at **132 columns × 15 rows** or larger for side-by-side comparison.
Try **Down** to select the original annual report. Type **`/q`** and press
**Enter**. There is no such form. Shrink the window, then press **Esc** to
recover the original. Try **`/8-k`** and **Enter** to see a missing document.

| While browsing | While finding a form |
| --- | --- |
| ↑ / ↓ select, Home / End jump | Enter selects the first exact form, ignoring case |
| `/` opens Find | Letters, digits, space, `-` and `/` append up to 20 characters |
| `q` or Esc quits | Backspace erases, Esc cancels, `q` types a letter |

At 80 × 16 the preview moves below the list. At 40 × 10 you see one
record. Below that, enlarge the terminal or use Ctrl+C to exit.
See the [screen examples](docs/mockups/README.md) and the
[design decision and test instructions](docs/brick-and-the-mockup.md).

## Design research
[Build and verification handoff](docs/build-verification-handoff.md) compares both demos with Common tooling issues #48 and #49, including the current checks and their acceptance gaps.

[How much of two terminal mockups can we share?](docs/shared-mockups/README.md)
compares the EDGAR and Ollama generators. A reproducible experiment measures
a common Haskell module and runs both demos through one terminal driver.

[The free walkthrough and deferred data backlog](docs/roadmap.md) gives
the verification order, the short blog demonstration and the three linked
milestones. The example uses today's SEC libraries. Historical acquisition
enhancements are outside its scope.

[A filing library that can explain what it knows](docs/filing-library.md)
separates local queries, durable decisions and external work. It covers
SQLite, event sourcing, CQRS and polyglot persistence. Run
`node docs/filing-library-check.mjs` with Node 24 for a small synthetic
replay and rollback experiment.

[Preparing an issuer for offline work](docs/issuer-downloads.md) proposes
bulk retrieval by CIK and filing year, visible network budgets, coverage
and recovery. These are research notes. The player does not download
filings or save a real library.

[How much interface can we derive from Haskell?](docs/haskell-ui-model.md)
tests a [compact Haskell description](design/Model.hs) that generates
Studio YAML, SCXML, a user guide and bindings. It also examines the real SEC API’s
opaque types, the limits of generic programming and a path to Brick.

[Color that helps a reader find the right filing](docs/color-in-the-terminal.md)
compares palettes, measures the rendered cells and explains the fallback
when the terminal or reader cannot rely on color.

[Finding the right EDGAR filing with fewer keys](docs/filing-ergonomics.md) compares
keyboard workflows, records what the existing browser shows at different terminal
sizes and proposes a single-list preview. The [field test](docs/filing-field-test.md)
uses synthetic filings to check whether readers can distinguish an original
from an amendment and hand over the right reference.

[Mockup languages for display and input](docs/mockup-languages.md) compares
terminal and GUI notations. The [worked example](docs/mockups/README.md)
shows the same filing at three widths and replays how a key changes meaning
when a field has focus. The design tools are optional and separate from Stack.

[From a playable specification to Brick](docs/brick-and-the-mockup.md)
maps the prototype to Brick 2.9, with application screenshots linked from
the gallery, five demo trials and eight extension compatibility checks.

[From a description of data to a family of views](docs/typed-views.md)
explores generating controls and entire screens with GADTs, then choosing
among them deterministically as result size and available space change.

## Run the Haskell starter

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

[Setup and terminal playback ownership](docs/binding-manifest.md#ownership-of-setup-and-terminal-playback) covers the shared launcher, local defaults and cross-demo test command.
