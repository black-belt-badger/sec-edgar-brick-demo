# SEC EDGAR Brick demo

## Parked on 31 December 2026

[Resume the 8-K filing field test (SEC/EDGAR #76)](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/76)

We integrated an offline filing browser in [PR #73](https://github.com/black-belt-badger/sec-edgar-brick-demo/pull/73). Its six Browse and Find scenarios passed 36 comparisons between Brick and the generated player across three terminal sizes in colour and monochrome. The four synthetic filings let a reader compare an amendment with its original and see when a primary document is unavailable.

The Haskell model supplies the bindings for both implementations. Playing the same tasks in each caught missing form examples and filing titles that a successful build alone could miss. We have checked behavioral agreement. Whether Find is easy for a finance professional to discover is still an open question.

**When we resume**, follow the [filing field test](docs/filing-field-test.md). Have someone locate the 8-K in the native browser and explain what they would do when its document is unavailable. Record where they hesitate before changing the design. Run `./play --generated` to compare the reference. SQLite persistence and live downloads are future work. Acquisition, bulk import and corrections are tracked in [#9](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/9), [#10](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/10) and [#11](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/11).

Build the demo and regenerate its four design artifacts with `make build`. The generator and terminal player use the same pinned revision of [tui-mockup-kit](https://github.com/black-belt-badger/tui-mockup-kit). Each demo owns its Haskell design and acceptance tests. Playback uses the checked-in bundle.
The [shared generator comparison](https://github.com/black-belt-badger/tui-mockup-kit/blob/ab6fd38219fd9ff272871708d57ed805bea7ee96/README.md#comparison-at-extraction) records which Studio and SCXML rules the kit owns. Filing comparisons, Find and selection history live in this demo.

## Browse filings in Brick

From the repository root, run the native walkthrough in a terminal:

```sh
stack build
stack exec sec-edgar-brick-demo -- --browse
```

Select a filing with ↑ or ↓. Type `/8-k` and press Enter to find the current report.
Its primary document is marked unavailable. Type `/q` and press Enter to see a
miss, then press Esc to return to the same filing. In Browse, q quits. Ctrl+C
exits from either mode. Set `NO_COLOR=1` for monochrome. The four filings are
synthetic and the executable runs offline.

The [generated mockup](docs/binding-manifest.md#pre-brick-baseline) is the
behavioral reference. The native app uses the same [filings and typed key
bindings](design/Model.hs), first-match ordering, field formatters and hints.
The [pure handler](app/Browser.hs) applies a command to the selected filing
and Find draft. The [Brick adapter](app/FilingApp.hs) receives decoded keys
and draws a single record, list and detail, or side-by-side comparison at
the reference sizes. Brick owns widget borders, spacing and terminal color
conversion. The SCXML, YAML, bindings and guide remain independently playable.

The [existing filing browser and plain summary](https://github.com/black-belt-badger/sec-edgar-demo)
run separately.

Browse searches the bindings enabled for the selected row. Find searches its explicit keys first and then handles a single character as form input. The kit returns the matching typed command. Selection, text filtering, paste and quit remain in the filing reducer. [Binding lookup contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/b9624a18b18f6ca3f2fe2a6e24b1cdf166b8c64b/README.md#applying-typed-bindings-in-a-native-reducer)

The adapter passes decoded physical key names to the browser. Tab is unbound here. A literal slash opens Find in Browse and becomes part of the form code while editing. [Vty decoding contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/4c6e73dfd3a37134e71ccf23f7fc35e33bbba227/README.md#from-vty-input-to-a-physical-key)

The shared Brick runner handles resize, monochrome mode, bracketed paste setup and exit. This demo sets its 40×10 minimum, maps physical keys to Browse and Find, and filters pasted form text by mode. The filing list, selection, comparison and Find field belong to this demo. [Adapter comparison](https://github.com/black-belt-badger/tui-mockup-kit/blob/7021dde5b549722432a84b0e24463a9b2a2a9ade/README.md#native-brick-adapters)

## Play the mockup

The optional terminal prototype uses four synthetic filings. It runs
independently of the native executable. First setup needs Git, Node.js 22.12+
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

## Verify the Brick slice

The shared test harness opens an isolated tmux terminal and sends the same keys to
the native executable and its generated reference. This demo reads the six archived filing traces and checks each selected accession, Find draft, miss message and primary document. Its paste and resize scenario also lives here.
[Harness contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/b40d28ed6c94613c47485731fedc9d01a746d56b/README.md#comparing-native-brick-to-a-generated-bundle)

Use Stack 3.11.1 with LTS 24.67 and GHC 9.10.3. The first build may download
the toolchain. With no arguments or with `--help`, the executable prints usage.

```sh
bash ci/verify.sh               # build, regenerate, check CLI, run pure traces, package
bash mockup/setup.sh            # once, for the generated reference player
node mockup/brick-traces.mjs    # requires tmux on PATH
```

Both tests read the [six archived scenarios](docs/mockups/traces.json).
`stack test` checks the native state, the selected filing and the draft after
each key. The [terminal comparison](mockup/brick-traces.mjs) drives the
installed executable with tmux and sends the same keys to the generated
player. It checks the visible accession, focus, draft, miss feedback and
exit at 40×10, 80×16 and 132×15. Run `npm --prefix mockup test` for the
mockup’s own contract and snapshot tests.

The pure suite keeps `checkStep` beside the archived trace format. It decodes each key and expected leaf, observes the draft, and checks when selection must survive Find or quit. The paste assertions use the same local browser directly. `foldM` already handles the shared work of sequencing keys. [Pure test comparison](https://github.com/black-belt-badger/tui-mockup-kit/blob/b7672056bef724439911a272bf77e6bde03a5163/README.md#pure-haskell-reducer-tests)

[Setup and terminal playback ownership](docs/binding-manifest.md#ownership-of-setup-and-terminal-playback) covers the shared launcher, local defaults and cross-demo test command.
