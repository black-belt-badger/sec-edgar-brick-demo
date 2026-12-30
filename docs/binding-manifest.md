# One terminal player for two Haskell designs

**Current integration.** The shared implementation now lives in [tui-mockup-kit](https://github.com/black-belt-badger/tui-mockup-kit). Run `make build` to regenerate the bundle. The measurements and vendoring discussion below describe the original experiment.

**30 December 2026 · [SEC/EDGAR #13](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/13) · [Ollama #6](https://github.com/black-belt-badger/ollama-brick-demo/issues/6)**

**The fourth file works.** The player can run either walkthrough from a
directory containing four files. The only application-specific input it
needs at startup is the path to [`bindings.json`](generated/bindings.json).
Switching applications requires no JavaScript changes, plugin or build.

## Audit against the original filing mockup

The [archived study](mockups/README.md) is a behavioral control for the same four synthetic filings. Today the archive also contains a frozen manifest and a short launcher guide added when the common player was adopted. The Salt and Mono Designer sketches, PNGs and independent key traces are review evidence outside the four-file generation target. The two bundles can be played side by side with `./play` and `./play --generated`. [Archive integration commit](https://github.com/black-belt-badger/sec-edgar-brick-demo/commit/ce5a2a6)

| Artifact | Preserved or deliberately changed | Observed drift |
| --- | --- | --- |
| [Studio YAML](mockups/filings.tui.yaml) → [generated](generated/filings.tui.yaml) | Same eight named layouts, four records, exact accessions, three viewports and original/amendment comparison. The color study deliberately moves Nord to Tokyo Night and gives a miss and an unavailable document distinct semantic colors and text cues. | Compact Find again suggests `Try 10-K, 10-K/A or 8-K.` in both versions. At 80 columns both also explain that the list stays in filing order. The detail headings identify Amendment, Annual report and Current report, and the wide comparison heading gives the selected filing type and period end. |
| [SCXML](mockups/filings.scxml) → [generated](generated/filings.scxml) | Same row states, Find leaves, shallow return history, exact first match, 20-character guard and final state. The original puts common Browse transitions on the parent. The generator emits them per row from the bindings. | All six original traces agreed after every key on active state IDs, session status and the complete `selected`/`query` snapshot. This covers the 54 recorded steps, including a miss, correction, cancel and row boundaries. |
| [Manifest](mockups/bindings.json) → [generated](generated/bindings.json) | Byte-for-byte identical. The archived compatibility copy supplies the same keys, payload and paste policy, view order and slot references. | No file difference at the audited revision. Identical slot references can still draw different wording from the two boards. |
| [Guide](mockups/guide.md) → [generated](generated/guide.md) | The short original key card becomes separate Browse and Find tables plus an accession answer key. Both describe the same first-match and cancel behavior. | Both guides now advertise Ctrl+C as an unconditional exit, including when the terminal is too small for ordinary shortcuts. |

### Pre-Brick baseline

Use the generated bundle as the reference for the offline Brick filing browser. Keep the archived board and traces as an independent check on what the reader can see and do. The accepted differences are the semantic palette, the explicit per-key captions, the shorter miss message, the per-row SCXML transitions and the expanded guide. For example, at 80 columns Browse spells out `Home first` and `End last`. After a miss, the message says `No exact match in this sample.` and the same frame offers `Backspace erase` and `Esc cancel`. These choices preserve the route back to the selected filing. [Color decision](color-in-the-terminal.md) · [Layout source](../design/Studio.hs)

Keep the form examples visible while editing, the descriptive filing titles and the unconditional Ctrl+C hint. These are regression checks for Brick. At 80×16 a reader can identify all four filings and see that finding a form preserves filing order. At 132×15 the original and its amendment each carry their own descriptive heading when selected. The archive’s illustration files remain historical examples.

**Verification at [a3c129c](https://github.com/black-belt-badger/sec-edgar-brick-demo/commit/a3c129c58717069958ef4d879b7260a3f4e2510e).** Both original README checks passed, covering six traces and eight rendered boards. Replaying the same 54 keys side by side yielded identical active states, complete data snapshots and session status after every key. The manifests also matched byte for byte. The player tests checked the displayed selection, Find and cancel behavior at 40×10, 80×16 and 132×15. [Original checks](mockups/README.md#replay-six-input-sequences) · [Key sequences](mockups/traces.json) · [Player assertions](../mockup/test.mjs)

Run the bundle and terminal checks from the repository root.

```sh
bash ci/verify.sh && bash design/check.sh
cmp docs/mockups/bindings.json docs/generated/bindings.json
npm --prefix mockup test && ./play --generated --check
bash mockup/terminal-test.sh
bash mockup/terminal-test.sh --mono
bash mockup/terminal-test.sh --generated
bash mockup/terminal-test.sh --generated --mono
```

All four text artifacts regenerated byte for byte. The archived and generated players both passed the real-terminal scenarios in color and monochrome, including resize, cancellation, exit and terminal restoration.

### First native Brick check

The [Browse and Find implementation](https://github.com/black-belt-badger/sec-edgar-brick-demo/commit/cc2b0e377b5b08dd98a2fe95f62dd8fbd763d057) passed all six archived scenarios. The pure handler matched the expected leaf, selected filing and draft after every key. In tmux the installed executable followed the generated player at all three reference sizes, for 54 keypresses per size. The same run passed with `NO_COLOR=1`. A separate terminal case checked bracketed paste, preservation of an unfinished Find across a resize below the minimum, and Ctrl+C restoring the terminal with exit status 130.

The comparison checks what the reader can identify and do, including the selected accession, search feedback and available document. Brick draws its own borders and spacing. Keep the four generated artifacts and archived traces as the independent reference for subsequent slices. [Run both checks](../README.md#verify-the-brick-slice)

## Try both with one installation

With the two checkouts side by side, run these commands from their parent.
Setup needs Git, Node.js 22.12+, npm and network access. The checked-in
examples then play offline without GHC, Brick, credentials or services.

```sh
cd sec-edgar-brick-demo
bash mockup/setup.sh
./play --generated
./play --manifest ../ollama-brick-demo/docs/generated/bindings.json
```

* **EDGAR.** Press Down, type `/q`, then Enter. Shrink the window to
  40 × 10. The failed query and the original accession stay visible.
  Esc returns to the same filing. Type `/8-k` and press Enter to jump
  to the filing with an unavailable document. Press `q` to exit.
* **Ollama.** Press Enter twice to reach `Hel`. Finish with Enter,
  stop with Esc or simulate a lost connection with `x`. After each result,
  press Enter to reset and repeat. At 132 × 20 the inspector shows which
  endings you have tried. Press `q` to exit.

The reverse works too. From a configured Ollama checkout, run
`./play --manifest ../sec-edgar-brick-demo/docs/generated/bindings.json`.
The path is relative to the caller. The board, chart and help live beside
the manifest. Add `--mono` for plain cells, `--check` to preflight without a
TTY or `--help` to read the adjacent guide without installing the player.

`./play --generated` always uses the local generated bundle. Plain `./play`
keeps the existing defaults. Ollama opens the generated replay. SEC opens
the original hand-authored board and chart with a frozen copy of their
bindings under `docs/mockups/`. The generator never reads or updates that
control. Both paths use the same runtime.

## Where a decision belongs

Edit the Haskell [model](../design/Model.hs) and its interpreters.
[Generate.hs](../design/Generate.hs) produces the following files together.

| Artifact | Owner | Question it answers |
| --- | --- | --- |
| `*.tui.yaml` | [Studio.hs](../design/Studio.hs) | Which cells, labels, styles, node IDs and viewport sizes exist? |
| `*.scxml` | [Interaction.hs](../design/Interaction.hs) | Which transitions and guards apply? What data survives a key or a reset? |
| [`guide.md`](generated/guide.md) | The same commands and hints | Which controls and effects should the reader expect? |
| [`bindings.json`](generated/bindings.json) | [Bindings.hs](../design/Bindings.hs) and the shared [Manifest.hs](https://github.com/black-belt-badger/tui-mockup-kit/blob/1c19135e98397b96183c9980aaa2c3d830add3e8/src/TUI/Mockup/Manifest.hs) | How does this key reach that chart, and where does its snapshot appear? |

Take the physical **Esc** key. Both terminals decode it as `escape`.
In EDGAR Find, the manifest sends `escape`. The chart restores shallow
history and clears the query. In Ollama the manifest sends `esc`. The
chart returns to the draft during review or records a stopped reader
during the pause. The player has no branch for any of these meanings.

Two actual key entries illustrate the other important difference.

```json
[
  {"key": "text", "event": "char", "sendKey": true},
  {"key": "x", "event": "letter_x"}
]
```

The first comes from EDGAR editing, the second from Ollama's pause.
A typed `x` in Find carries a string payload. The pause receives a named
event without a payload. Both Haskell producers reuse the event names
from their own chart compiler. No transition target appears in the manifest.

## Applying the binding contract

The generated filing manifest joins `filings.scxml` to `filings.tui.yaml`. Its six scenes cover the four selected rows plus `editing` and `noMatch`. The two Find leaves inherit their events from the chart’s `find` parent. Each leaf lists its own physical keys. The parent and its shallow-history target need no screen entry. [Generated manifest](generated/bindings.json) · [Version 1 player contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/829d9bf86bad03f7c4f011607817a4f0bac8b0da/README.md#binding-manifest-v1)

**Follow a failed search.** In Browse, slash sends `char` with `/` as its payload and the chart enters Find. Type or paste `q` there and the `text` fallback sends `char` with `q`. The chart appends it to `query`. Enter sends `enter` without a payload. With no matching form, the chart enters `noMatch` and keeps the selected filing. The four Browse scenes ignore paste, so pasting `q` in Browse cannot activate its quit shortcut. [Filing chart](generated/filings.scxml)

**Read that result at two sizes.** The wide view selects a results row from `selected`, copies the detail pane and keys bar from the no-match template, and fills the Find input from `query`. At 40×10 the compact `noMatch` view first uses `content` to retain the selected card’s `keepOnFind` items and append `compactFind`. Then `input` fills the inserted field and `label` changes the hint to the `miss` fragment. Slot order matters because those nodes arrive with the fragment. The six scenes have 18 ordered view entries sharing eight template names. Across them the filing design uses `select`, `copy`, `pane`, `content`, `input` and `label`. [Studio board](generated/filings.tui.yaml)

The demo owns row order, the comparison pair, match and cancel behavior, and the wording and placement of the miss. The player supplies dispatch and projection. From this checkout, `./play --generated --check` preflights the generated bundle and `npm --prefix mockup test` exercises the filing scenarios. [Haskell projection](../design/Bindings.hs) · [Filing tests](../mockup/test.mjs)

## How the generated filing chart runs

`filings.scxml` starts in `browse/amendment`. Its two compound states reflect two tasks. Browse has four filing-row children and a shallow history node, `returnRow`, whose default is `amendment`. Find has two children, `editing` and `noMatch`. Each row assigns its own ID to `selected` on entry. The chart keeps that value while Find uses the separate `query` string. These six leaves each have a manifest scene. Reaching the final `closed` ends the session. [Generated filing chart](generated/filings.scxml) · [Manifest](generated/bindings.json)

| Keys from startup | Active leaf | What happens in the chart |
| --- | --- | --- |
| Down, / | `editing` | Down selects `original`. The Browse `char` guard recognizes slash and enters Find. Browse history remembers the row. |
| z, Enter | `noMatch` | Find appends the character, tries the exact form guards and takes the last, unconditional Enter transition. This internal transition preserves `query = "z"` and `selected = "original"`. |
| Esc | `original` | Find’s exit action clears the query. The history target restores the row visited before Find. |
| /, 8, -, k, Enter | `current` | The case-insensitive guard for 8-K succeeds. Exiting Find clears the query and entering the matched row updates `selected`. |

Both Find children inherit their transitions from `find`. Its character guard accepts a single ASCII letter, digit, space, slash or hyphen while the query is under 20 characters. Typing and Backspace target `editing` internally, so correcting a miss keeps the draft. The order of the Enter guards matters. The 10-K guard targets `original`, the first annual filing in fixture order, even though `prior` also has that form. The demo owns this choice, the edit rules and the cancel destination. In a temporary copy, pointing that guard at `prior` still passed player preflight and returned the wrong filing. [Chart generator](../design/Interaction.hs) · [Filing acceptance traces](mockups/traces.json)

## Reading the generated filing board

The board contains eight named layouts for six playable scenes. Four row layouts and the two Find layouts inherit the board’s 80×16 viewport. Each stacks an issuer bar, the filing list, a detail or Find pane and the key bar. Every scene can also request the same `wide` or `compact` layout, giving 18 manifest view entries. The two-column board with a gap of 48 arranges examples in Studio. The terminal chooses one layout using the active scene’s ordered views. [Generated board](generated/filings.tui.yaml) · [Manifest](generated/bindings.json)

| Viewport | What the reader sees | How the board supplies it |
| --- | --- | --- |
| 132×15 wide | A 68-column filing list alongside a flexible comparison or detail pane. | For the original and amendment, `player.comparisons` supplies the authored pair. For other rows and Find, the manifest copies the relevant detail pane from a standard template. |
| 80×16 standard | A list above the selected filing or Find form. | YAML aliases reuse the header, column headings and list items. The template supplies the detail, and slots set the live selection and query where needed. |
| 40×10 compact | A single filing card. During Find, the reader can still see the issuer, row count and accession while editing. | `player.compact` provides a card per row. Find retains the items tagged `keepOnFind`, appends `compactFind`, then fills its input. On a miss, the `miss` fragment replaces the hint. |

Two kinds of reuse are visible in the YAML. The parser resolves an alias such as `*rows` when it reads the file. The player selects a compact card later, using the live `selected` value. In a session on the original filing, searching for `z` and pressing Enter showed the same accession and miss message at 40×10, 80×16 and 132×15. The demo owns which comparison to show and which facts survive a narrower terminal. Edit its Haskell layout and slot declarations together when that choice changes. [Layout generator](../design/Studio.hs) · [Slot declarations](../design/Bindings.hs) · [Rendered filing tests](../mockup/test.mjs)

## Reading the generated filing guide

Run `./play --generated --help` to read *Find a filing in the offline sample*. Bare `./play --help` selects the original mockup because this repository also ships `docs/mockups/bindings.json`. Both commands work before player setup. [Generated guide](generated/guide.md) · [Original guide](mockups/guide.md)

The filing reader needs to choose a key and verify the resulting record. The guide introduces the selection marker and input cursor, then gives one row per binding under Browse and Find. Esc closes Browse but discards a Find draft and restores the previous filing. In Find, q counts as text. Enter selects the first exact form in display order, ignoring case.

The lookup table gives the reader an independent way to recognize the result on screen. For `10-K`, it lists the 2025-11-14 filing with accession `0000000099-25-000017`. The table and chart both use `firstMatches`, so four fixture rows yield three distinct form entries. The demo also explains what an unavailable filename and a shared reporting period mean in this sample. Its Haskell model supplies the bindings and fixtures, and `Interaction.manual` owns the interpretation and wording. The kit formats the Markdown and the launcher prints it. [Guide generator](../design/Interaction.hs) · [Rebinding check](../design/check.sh)

## Reproduce the checks

Run in either checkout after setup. Stack is needed for generation and
tmux for the terminal checks. The first command intentionally refreshes
the four text artifacts. The second uses temporary copies.

```sh
make build
bash design/check.sh
./play --generated --check
npm --prefix mockup test
bash mockup/terminal-test.sh --generated
bash mockup/terminal-test.sh --generated --mono
```

From SEC run `bash mockup/check-shared.sh ../ollama-brick-demo`. From Ollama
run `bash mockup/check-shared.sh ../sec-edgar-brick-demo`. The
[cross-check](../mockup/check-shared.sh) stages the other demo's four files and runs its terminal acceptance test using this installation of the pinned shared player.

[Contract tests](https://github.com/black-belt-badger/tui-mockup-kit/blob/0deeeaf97ef59f77166b5af741c8118294be55ed/test/contract.mjs) change a physical key in JSON
alone and reject broken bundles. The separate Haskell mutation tests
change `/` to `?` or `x` to `z` and play the regenerated files, including
the old key as a negative check. The independent [scenario tests](../mockup/test.mjs)
check task outcomes. Generating expectations from the model would miss an
incorrect decision shared by all four outputs.

## Result and cost

| Generated design | Playable leaves | Ordered view references | Key entries | Slots |
| --- | ---: | ---: | ---: | ---: |
| SEC/EDGAR | 6 | 18 | 34 | 37 |
| Ollama | 17 | 51 | 45 | 143 |

EDGAR reuses eight Studio templates across those 18 references. Ollama
has 51 distinct templates. A separate comparison against the archived
[SEC](https://github.com/black-belt-badger/sec-edgar-brick-demo/tree/35afd3850c8622cc16a24c4c78931dd46cc77857)
and [Ollama](https://github.com/black-belt-badger/ollama-brick-demo/tree/655bf3052daf0658527a3a1598ee200ff9e87442)
players matched 431 keystrokes over 15 sessions, 446 chart checkpoints,
3,951 frames including plain cells and ANSI, and 878 too-small probes.
That one-time comparison included the original SEC control.

The earlier extraction left two JavaScript adapters. This version removes
both from playback and adds validation. Counting physical lines in
`design/*.hs` and `mockup/{preview,terminal}.mjs`, with common code counted
once, the two originals had 832 Haskell and 311 JavaScript lines. This
experiment has 995 and 323. That is **175 more lines overall**. Application
authors now own 928 lines between them, down from 1,143. The common
implementation owns 67 Haskell and 323 JavaScript lines. Generated files,
tests, setup, launchers and documentation are excluded.

The main benefit is that a new design using this vocabulary can travel as
four inspectable files. Keep the vocabulary small. Try a third task before
publishing a library or adding a general expression language. This remains
an offline pre-Brick experiment with fixed examples, a Node runtime and
no persistence or service calls.

## Ownership of the manifest and guide

The filing model owns Browse and Find commands, row-boundary restrictions, literal shortcuts and the text fallback. Its generator decides when a key carries a character, when paste is allowed and how the selected filing supplies the compact, standard and wide views. In the guide it keeps separate Browse and Find tables and derives the first-match accession examples from the same fixture as the chart. The form-matching explanation and the meaning of an unavailable document are filing-specific.

The kit supplies the typed binding pair, physical key spelling, manifest JSON serializer, and Markdown code-span and table rendering. The generator produces each artifact directly from the Haskell design. [Comparison and shared API](https://github.com/black-belt-badger/tui-mockup-kit/blob/554c0eacfb41bcc8f5cadf63bf68789414eb31b8/README.md#generating-binding-manifests-and-user-guides)

### What the filing model checks at compile time

In [Model.hs](../design/Model.hs), `Command mode` indexes commands by the input mode in which they are legal. The two tables have types `[Binding Browse]` and `[Binding Find]`, where `Binding mode = BindingOf PhysicalKey (Command mode)` after expanding the local `Key` alias. Esc can therefore mean `Quit` in Browse and `Cancel` in Find. Putting `Quit` in the Find table fails to type-check. The index describes the source mode. For example, `Begin :: Command Browse` gives no target state in its type.

The four selected filings share Browse, and the editing and no-match states share Find. [Interaction.hs](../design/Interaction.hs) filters `Previous` off the first row and `Next` off the last, and defines where `Begin` and `Submit` lead. Row order, the original/amendment pair and which matching filing to select are filing decisions. Giving every row its own type would add no information to the command tables.

A separate GADT, `Field r`, lets the summary put a form, a date and an accession in one ordered list. Each constructor packages a field name and a formatter for that field’s actual Haskell type. For example, the accession formatter accepts `Accession`. GHC checks that agreement. The demo chooses which fields to show, their labels, widths and the fallback for a missing primary document. [The generator](../design/Generate.hs) checks field coverage and fixture identifiers. [The design checks](../design/check.sh) exercise both failure points by putting `Quit` in Find and adding an unreviewed filing field.

Keep both GADTs here. Ollama needs phase-indexed pages and route-dependent bindings, and has no corresponding record-field projection. The kit’s ordered key/action pairs and physical key vocabulary already cover the common operation. [Replay model](https://github.com/black-belt-badger/ollama-brick-demo/blob/0ec477f17c4867eb0668719806f16f005d811986/design/Model.hs)

### From filing bindings to scenes

`bindingsJSON` numbers the four rows in `sample` and emits one Browse scene per row, followed by `editing` and `noMatch`. It reuses `rowBindings i` from the chart generator: the first row omits Up, the last omits Down. Browse ignores pasted shortcuts. Both Find scenes accept pasted text. [Filing projection](../design/Bindings.hs) · [Chart and row bindings](../design/Interaction.hs)

The model already uses the kit’s `PhysicalKey`. For each available `Bind k action`, the manifest takes the key, calls the local `eventName` and passes the payload flag to `bindEvent`. For example, Browse maps both `/` and `q` to `char` and sends the actual character. In Find, the `text` fallback sends printable input as `char`; Esc sends `escape` without a payload. SCXML maps those events to transitions and effects. The manifest contains the input mapping.

The six scenes each offer wide, scene-specific standard and compact views in that priority order. Across 18 view entries they reuse eight Studio template names. Wide views select the filing and show the authored comparison pane for the paired filings or copy the scene’s detail pane otherwise. Find adds a query input; the compact no-match view also supplies the miss label. Those choices require the filing model. [Generated manifest](generated/bindings.json)

Keep the projection local. The kit already supplies the binding pair, key spelling, `bindEvent`, scene/view/slot types and ordered JSON writer. A list helper would still need the demo to specify which bindings exist and what event and payload each one sends.

### From filing commands to the chart and guide

`Interaction.chart` compiles the mode-indexed commands in `browse` and `findForm`. Browse has a child state per filing. `rowBindings` removes moves beyond the list edges for both the chart and manifest. Entering a row assigns `selected`. Find’s parent handles text entry, erase and submit for both `editing` and `noMatch`. Internal transitions keep the draft while editing; leaving Find clears it. Esc targets shallow history to restore the previous filing.

Submit shows why the compiler and manual belong together. `firstMatches` keeps the first row for each form code in display order. The chart emits a guarded transition for each candidate and puts the unguarded miss last. The guide uses the same candidates for its form, date and accession table. In the reviewed fixture, entering `10-k` selects `original`, and the guide identifies its accession as `0000000099-25-000017`. Changing display order can change both results. [Compiler](../design/Interaction.hs) · [Generated chart](generated/filings.scxml) · [Generated guide](generated/guide.md)

The Browse and Find help tables pass ordered bindings, key labels and local command descriptions to `Guide.bindingHints` and `Guide.table`. The filing demo owns the distinction between short screen hints and full help, the input limit, lookup rules and filing caveats. The kit renders the XML and Markdown primitives. Shallow history, payload guards and first-match precedence have one consumer here.

### From filing fields to Studio layouts

`Studio.board` takes the ordered `sample`, the typed field descriptions and the authored comparison pair. `columnLine` uses each field’s title, width and formatter to produce aligned headers and rows. `detail` distinguishes a reporting period from an event date and formats a missing primary filename as “unavailable in this sample”. The local color roles distinguish selection, unavailable data and a failed search. The cursor and labels also carry that meaning in monochrome. [Layout generator](../design/Studio.hs) · [Generated board](generated/filings.tui.yaml)

| Authored viewport | What the reader sees |
| --- | --- |
| Standard, 80×16 | Six frames inherit the board viewport: four filing selections and two Find states. The list sits above details or the focused form input. YAML anchors reuse the header, column labels and row values. |
| Wide, 132×15 | One template places a 68-column results pane beside a comparison pane. For the authored pair the player shows the selected and same-period filings. For other scenes the manifest copies the relevant detail pane. |
| Compact, 40×10 | One borderless card uses fragments keyed by filing. Find retains the issuer, count and accession, then appends the input and hints. The no-match scene supplies the miss label. |

Across six scenes the manifest makes 18 view references to eight board templates. It tries wide, standard and compact in that order, using the first viewport that fits. The kit supplies the YAML primitives and performs the selection and slot updates. The demo owns the field policy, anchor and fragment names, pane widths, comparison relationship and content retained during Find. [Filing view bindings](../design/Bindings.hs)

## Ownership of setup and terminal playback

Run `bash mockup/setup.sh` once. The demo installs its locked npm dependencies and delegates the pinned Studio build to the installed kit. Run `./play` to open the hand-authored filing control, or use `./play --generated` for the Haskell-generated filing bundle. Help works before setup, and playback works offline after setup.

The kit maintains the flags, help selection and player launch in `cli/play`. This repo checks in the kit's standalone launcher at `./play` so a fresh clone can read its guides immediately. When upgrading the kit, copy `mockup/node_modules/@black-belt-badger/tui-mockup-kit/cli/play` to `play` and preserve its executable bit. The npm suite checks the two files for equality.

The local `mockup/check-shared.sh` calls the kit's cross-demo harness with this installation and the peer checkout. The kit stages the peer's four files and runs the peer's terminal scenario. This demo owns its dependency pins, default bundle, guides, fixtures and Find, filing selection and cancellation assertions in `mockup/terminal-test.sh`. [Kit launcher contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/f8c5a5f71c65f8cdf321ab867b47a29734cd0e25/README.md#installing-and-launching-a-demo)

The terminal test sources `test/tmux.sh` from the installed kit. The kit starts a private tmux server, drives keys and bracketed paste, resizes the window, captures cells and records tty settings around each player run. This demo chooses the filing rows, Find input and expected results, compact window sizes and cancellation path. It checks monochrome cells, normal exit and tty restoration.

## JavaScript player tests

The kit checks viewport selection across authored boundaries, projection without session changes, unmapped input and independent sessions. Its test helpers load the board named by the manifest, check exact viewport and monochrome cells, and compare projections with independently compiled Studio snapshots. The filing tests select the eight reviewed snapshots and check filing order, accession numbers, filenames, lookup input, cancellation, colors and contrast. The same traces run against the original and generated boards. Run both layers with `npm --prefix mockup test` after setup.

### Paste in Browse and Find

The four Browse scenes ignore paste, including `q/`. Editing and NoMatch use
the manifest’s text fallback. Their chart and the native browser accept ASCII
letters, digits, space, slash and hyphen up to 20 characters including the
existing draft. An accepted character clears the miss and returns to Editing.
Rejected input leaves the draft and selection alone. Enter submits only when
pressed as a key. The native adapter unpacks Vty’s bytes with ByteString.Char8;
the form’s ASCII filter excludes non-ASCII bytes.

The terminal tests paste into a miss on the second filing, including a slash,
space, punctuation, non-ASCII text, controls and more characters than fit.
They check the resulting draft and the filing that remains selected. Run
`bash mockup/terminal-test.sh --generated` and `node mockup/brick-traces.mjs`.
The shared tests cover marker handling, dispatch and native byte delivery.
[Kit paste contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/e981da42e769e226e9c8b5475718761ef61f322b/README.md#bracketed-paste-from-the-terminal-to-the-app)

### Resizing with a Find draft

At 40×10, select the second filing and enter `8-k` in Find. Both the generated
player and Brick show a resize hint at 39×10 or 40×9. Enter, Backspace and a
pasted `10-K` at either size leave the draft alone. At 40×10 the field still
reads `8-k` and the selected accession still ends in `000017`. The next Enter
submits that draft and selects the 8-K ending in `000016`.

The [generated-player scenario](../mockup/terminal-test.sh) and the
[native scenario](../mockup/brick-traces.mjs) own these filing assertions.
The shared tests own the two independent thresholds, the warning, input
suppression, recovery at the exact minimum and interrupt handling.
[Kit resize contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/f1ed3f9e1baa3d1e4ce82a14c38f0e0450dbe249/README.md#resizing-below-the-minimum)

Reproduce with `bash mockup/terminal-test.sh --generated` and
`node mockup/brick-traces.mjs` after setup and build.

### Quitting Browse and Find

In Browse both `q` and Escape reach the chart’s final `closed` state. In
Brick, the typed `Quit` command sets the browser mode to `Closed`, and the
adapter returns `Nothing` to the runner. Both processes exit with status 0.

In Find, `q` edits the draft. Escape cancels Find and returns to the selected
filing. Pressing Escape again in Browse quits. Physical Ctrl+C exits directly
with status 130, even with text in the field or a resize warning on screen.
The filing scenarios own these mode and selection checks. The kit verifies
the exit status and the terminal that the calling shell receives.

Run `bash mockup/terminal-test.sh --generated` and `node mockup/brick-traces.mjs`
after setup and build. [Shared exit contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/d4a2288c28020c07b56f4d01985ff9046a3f3bba/README.md#normal-quit-and-ctrlc)

### Starting the filing browser

The native executable prints its overview with no arguments or with
`--help`. Only `--browse` enters Brick. An unknown option prints usage to stderr and exits 1.
`./play --generated` opens the reviewed mockup and `--check` validates the bundle headlessly.

Browse opens on the 10-K/A amendment, first of four offline sample filings. The selected accession is `0000000099-25-000018`, the primary document is `amend-2025.htm`, and the Find draft is empty. The player test starts at 39×10 and grows the terminal to show that selection before the first keypress. The native trace checks the initial state against the same generated reference at all three supported layouts.

These launch options and first-screen assertions belong to this demo. The kit
tests terminal eligibility, mode changes, first-frame failure and restoration.
Run `bash ci/verify.sh`, `bash mockup/terminal-test.sh --generated` and
`node mockup/brick-traces.mjs` after setup.
[Shared startup contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/bd2e66e9aafc9ada47c3aaccacbdcaab84e0d20a/README.md#startup-and-the-first-frame)

### Find misses and runtime exceptions

A failed form lookup keeps Find open with its current draft and selected filing. In the terminal scenario the miss shows `q` on accession `0000000099-25-000017`. Editing the query or cancelling still works. The filing tests own the selection, draft, message and subsequent action.

Exceptions escaping terminal input handling or rendering follow the kit’s
fatal-error path. Its neutral tests check a diagnostic, exit status 1 and
restoration after a successful frame and keypress. The local terminal suite
runs the installed player fault tests. The native fault probe lives in the kit.
Run `bash mockup/terminal-test.sh --generated` and
`node mockup/brick-traces.mjs` after setup and build.
[Shared runtime failure contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/4e5cdecd4ffa869c5d84ecc5e2e4207171f9672c/README.md#input-and-redraw-failures-after-startup)

## Losing the terminal

The player and Brick runner inherit the kit's EOF, SIGHUP and SIGTERM handling.
With a live terminal both signals restore the shell. On disconnect the parent can
observe exit 129. Browse selection, Find editing and filing assertions remain in this demo.
The installed player runtime suite and the kit's native probe exercise the terminal lifecycle.
On Linux the PTY fixture uses Ruby's standard library, `stty` and `ps`.
[Shared terminal-loss contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/b77d4a4c2db93de774e3359473cc75c32cf9a2a8/README.md#eof-sighup-and-sigterm-after-takeover)

Verified with `bash ci/verify.sh`, `npm --prefix mockup test`, the generated
terminal suite and `node mockup/brick-traces.mjs`. All six filing scenarios
passed at three sizes in color and monochrome. Both attached signals also
passed through `./play --generated` and the installed `--browse` executable
with the expected exit status and restored tmux pane.

## Suspend and resume

Select the annual filing and enter `8-` in Find. The same
scenario runs against the generated player and the native executable. Ctrl+Z
returns the tty to the shell. Resize there and run `fg`. Repeat with an
external SIGTSTP. The 40- and 80-column frames retain the draft and accession\nending in `000017`. Paste `!k` to finish the filtered draft as `8-k`, then\nEnter selects the 8-K ending in `000016`.

The kit owns the tty, stop status, paste mode and redraw checks. The demo owns
the session assertions in `mockup/terminal-test.sh`. Its native comparison
suite calls the same scenario. [Shared job-control contract](https://github.com/black-belt-badger/tui-mockup-kit/blob/7b3c00b8926af0d9991aa49134db56ebab50f79b/README.md#suspending-a-foreground-job-and-resuming-it)

Verified with `bash ci/verify.sh`, `npm --prefix mockup test`, the generated
terminal suite and `node mockup/brick-traces.mjs`. All six filing scenarios
passed on Brick at three sizes in color and monochrome. The peer installation
also ran this demo's generated terminal scenario in monochrome.

## Physical disconnect of the installed executable

With the earlier kit pin `17e8d90`, the installed demo exited normally with
129 on physical disconnect, but Vty printed `setTerminalAttributes` to an
independent stderr. The native executable was verified with Stack and npm pinned to
`af96140c418d65ef7f5721746e0ba38722c654a1`. The shared Linux runner checks for a hung-up
input when Vty’s resume callback gets `EIO` reapplying terminal attributes.
The kit tests that the same error still reports on a live PTY.
[Trace and shared regression](https://github.com/black-belt-badger/tui-mockup-kit/blob/af96140c418d65ef7f5721746e0ba38722c654a1/README.md#vty-diagnostics-on-a-disconnected-input)

A Linux supervisor ran the installed `sec-edgar-brick-demo --browse` in a fresh
132×20 PTY. It opened Find and waited for `Esc cancel`, verified the child
owned the foreground process group and controlling session, then closed the last
PTY master. In 100 of 100 runs, the parent observed `WIFEXITED` with
`WEXITSTATUS == 129` (raw status 33024). Captured stderr totaled zero bytes.

`bash ci/verify.sh` regenerated the Studio YAML, SCXML, bindings and guide
byte-for-byte. `npm --prefix mockup test` and the generated-player terminal
suite passed. `node mockup/brick-traces.mjs` passed all six filing scenarios
at three sizes, both in color and with `NO_COLOR=1`.

The JavaScript player's separate input-only PTY check returned 1 once during
verification. The complete generated-player suite passed on rerun, as did 50
isolated repetitions of the input-only check. The next section records the shared fix.

## Input-only disconnect of the generated player

The input-only check used `tui-mockup-kit` at
`e8dac973343ac55e92c4040e063b471c739e42d3`. The JavaScript player briefly
rechecks a Linux stdin `read EIO` when the descriptor still appears attached.
The kernel can wake the reader before the tty check detects the hangup.
[Shared fix, regression and 100 ms confirmation window](https://github.com/black-belt-badger/tui-mockup-kit/blob/e8dac973343ac55e92c4040e063b471c739e42d3/README.md#player-read-eio-on-input-only-disconnect)

On Linux 6.12 with Node 24.22.3, a supervisor started `./play --generated`
at 132×20 with separate input and output PTYs and independently captured stderr.
It opened Find and waited for `Esc cancel`, verified that the player had no
controlling tty, then closed only the input master. In 100 of 100 trials the
parent saw `WIFEXITED` with `WEXITSTATUS == 129` (raw status 33024). Stderr
was empty and the surviving display received all three reset sequences for
the main screen, visible cursor and ordinary paste.

Three further trials used the kit’s read-error fixture through the same
launcher to deliver `EIO` just before the input master closed. All exited
normally with 129 and empty stderr. Keeping the input attached in three
control trials produced exit 1 and the original read-error diagnostic.

`bash ci/verify.sh` regenerated the four artifacts byte-for-byte, ran the
Haskell tests and built the source distribution. `npm --prefix mockup test`
and `bash mockup/terminal-test.sh --generated` passed. The native comparison
suite (`node mockup/brick-traces.mjs`) passed all six filing scenarios
at three sizes in both color and `NO_COLOR=1` runs.

## Output-only disconnect in both runners

The output-only tests used Stack and npm pins at `f8190e34b64edb1acbe6e7e59c22268653787937`.
The Linux supervisor launched `./play --generated` and the installed
`sec-edgar-brick-demo --browse` at 132×20 with separate input and
output PTYs. It disabled echo on stdin, saved `stty -g`, checked that
takeover changed those settings, and opened Find and waited for `Esc cancel`.

| Output master closed | Generated player | Brick executable |
|---|---:|---:|
| Idle, with no controlling tty | 25/25 | 25/25 |
| Idle, with stdout as the foreground controlling tty | 25/25 | 25/25 |
| During a redraw, with no controlling tty | 25/25 | 25/25 |

Each pass required a normal exit of 129 (`waitpid` raw status 33024), empty
stderr and an exact match to the original stdin settings after exit. The
supervisor kept the input master open throughout. In the redraw trials only,
a temporary write wrapper paused the next display write after
the supervisor typed `8` in Find. The supervisor closed the output master and released the
writer to make its real system call. The idle trials used the ordinary launchers.
[Shared output-loss regression](https://github.com/black-belt-badger/tui-mockup-kit/blob/f8190e34b64edb1acbe6e7e59c22268653787937/README.md#output-only-disconnect-after-takeover)

`bash ci/verify.sh` regenerated the four artifacts byte-for-byte, ran the Haskell
tests and built the source distribution. `npm --prefix mockup test` and
`bash mockup/terminal-test.sh --generated` passed. `node mockup/brick-traces.mjs`
passed all six filing scenarios at three sizes in color and with `NO_COLOR=1`.

## Disconnecting two separate PTYs

The split-PTY tests used `tui-mockup-kit` at `c51473e643732e832d795714db8f04072021fff5`.
On Linux 6.12.122, a supervisor launched `./play --generated` and the installed
`sec-edgar-brick-demo --browse` at 132×20 with separate input and output PTYs.
It opened Find and waited for `Esc cancel` before closing the masters.
Each row covers 25 launches apiece with stdin controlling, stdout controlling,
and no controlling tty. The supervisor checked the controlling device and
foreground group in `/proc`. For concurrent closure, two workers held one
final master reference each and a pipe barrier released them together.

| Close order | Generated player, normal exit 129 | Brick, normal exit 129 |
|---|---:|---:|
| Stdin first | 75/75 | 75/75 |
| Stdout first | 75/75 | 75/75 |
| Concurrent release | 75/75 | 75/75 |

Every child finished within the eight-second exit deadline and stderr was empty.
The supervisor distinguished normal exit 129 (raw wait status 33024) from
termination by SIGHUP (raw status 1). The initial filing matrix passed all 225 native trials.
In a further 500 native launches with stdout controlling, closing stdin and
then stdout back-to-back produced 497 normal exits of 129 and three SIGHUP
terminations.
[Shared runner regression](https://github.com/black-belt-badger/tui-mockup-kit/blob/c51473e643732e832d795714db8f04072021fff5/README.md#closing-both-separate-ptys)

`bash ci/verify.sh` regenerated the four artifacts byte-for-byte, passed the
Haskell tests and built the source distribution. `npm --prefix mockup test`
and `bash mockup/terminal-test.sh --generated` passed. Running
`node mockup/brick-traces.mjs` in color and with `NO_COLOR=1` passed all
six filing scenarios at three terminal sizes (36 comparisons).

## Controlling stdout closes during cleanup

The controlling-stdout tests used `tui-mockup-kit` at `fcf1a0170876b86a11935b7e3cf4c887dc4d11a8`.
On Linux 6.12.122, a supervisor launched the installed `sec-edgar-brick-demo --browse`
with two 132×20 PTYs. It opened Find and waited for `Esc cancel`. It verified that the
child was the foreground session leader on the stdout PTY, then closed stdin's master.

To force the late close, a temporary `LD_PRELOAD` wrapper paused cleanup
immediately after the real `sigaction(SIGHUP, …)` installed the final disposition.
The supervisor checked that disposition in `/proc`, closed stdout's master,
and released the fixed executable. With the old pin, all three control runs
died by SIGHUP after restoring `SIG_DFL`. With the new pin, all 100 forced
runs installed `SIG_IGN` and exited normally with code 129. A separate syscall
trace showed `exit_group(129)` and `wait4` reporting `WIFEXITED`.

The ordinary executable also exited normally with 129 in 500/500 back-to-back
stdin-first closes. In both sets of fixed trials the raw wait status was
33024, stderr was empty, and each child exited within eight seconds.
[Kit fix and regression](https://github.com/black-belt-badger/tui-mockup-kit/blob/fcf1a0170876b86a11935b7e3cf4c887dc4d11a8/README.md#controlling-stdout-closes-after-brick-teardown)

`bash ci/verify.sh` regenerated the four artifacts byte-for-byte, passed the
Haskell tests and built the source distribution. `npm --prefix mockup test`
and `bash mockup/terminal-test.sh --generated` passed. `node mockup/brick-traces.mjs`
passed all six filing scenarios at three sizes in color and with `NO_COLOR=1`
(36 comparisons against the generated reference).

## Controlling stdin closes during cleanup

The controlling-stdin tests used `tui-mockup-kit` at `63dd7a98b7f0e843f1772045d34398ed155f023f`,
which adds the symmetric regression for the existing Brick runner.
On Linux 6.12.122, the installed `sec-edgar-brick-demo --browse` reached
Find (`Esc cancel`) on two separate 132×20 PTYs. The supervisor verified in
`/proc` that stdin was the child's foreground controlling terminal and closed
stdout's master first.

The temporary timing wrapper paused the executable after the real
`sigaction` installed the cleanup disposition. The supervisor confirmed
`SIG_IGN` for SIGHUP, closed stdin's master, then released the executable.
All 100 forced runs exited normally with 129. A syscall trace confirmed
`exit_group(129)` and the parent's `WIFEXITED`. As a negative control,
the pre-fix executable built with `c51473e` died by SIGHUP in 3/3 forced runs.

Without the wrapper, 500/500 back-to-back stdout-first disconnects also
exited normally with 129. In both tests at the new pin, stderr was empty
and every child exited within the eight-second deadline.
[Kit regression](https://github.com/black-belt-badger/tui-mockup-kit/blob/63dd7a98b7f0e843f1772045d34398ed155f023f/test/terminal-loss.rb)

`bash ci/verify.sh` regenerated the four artifacts byte-for-byte, passed the
Haskell tests and built the source distribution. `npm --prefix mockup test`
and `bash mockup/terminal-test.sh --generated` passed. `node mockup/brick-traces.mjs`
passed all six filing scenarios at three sizes in color and with `NO_COLOR=1`
(36 comparisons against the generated reference).

## Inherited SIGHUP in both PTY close orders

The inherited-policy tests used `tui-mockup-kit` at `ea7f8b930bbd451b8073a481943fb0fefa7ebade`.
On Linux 6.12.122, the installed `sec-edgar-brick-demo --browse`
entered Find (`Esc cancel`) on separate 132×20 input and output PTYs.
GNU `env` set the child's SIGHUP policy before exec. The parent tested stdin-first
and stdout-first disconnects with either PTY as the foreground controlling terminal.

| SIGHUP at exec | Controlling PTY closed first | Controlling PTY closed second | Normal exits with 129 |
|---|---|---|---:|
| Blocked, default handler | Default | Ignore | 160/160 |
| Unblocked, ignored | Ignore | Ignore | 160/160 |
| Blocked and ignored | Ignore | Ignore | 160/160 |

The middle columns give the handler observed during executable cleanup. In half
the runs, a timing hook paused the process before main to verify its inherited
mask and handler in `/proc`, then again after the real cleanup `sigaction`.
The parent verified the installed handler, closed the second master and released
the child. In the other half it closed both masters back-to-back with the
executable running normally. Each combination ran 20 times. All 480 children
exited within eight seconds with empty stderr. The parent observed raw wait
status 33024 (`WIFEXITED` true, `WEXITSTATUS` 129) every time.
With the previous `63dd7a9` executable, the same handler check detected a return
to default when SIGHUP started ignored and controlling stdin closed first.
[Shared lifecycle contract and regression](https://github.com/black-belt-badger/tui-mockup-kit/blob/ea7f8b930bbd451b8073a481943fb0fefa7ebade/README.md#inherited-sighup-on-brick-disconnect)

`bash ci/verify.sh` regenerated the layout, SCXML, bindings and guide byte-for-byte,
passed the Haskell tests and built the source distribution. `npm --prefix mockup test`
and `bash mockup/terminal-test.sh --generated` passed. Against the generated
reference, `node mockup/brick-traces.mjs` passed in color and with `NO_COLOR=1`
for all six filing scenarios at 40×10, 80×16 and 132×15 (36 comparisons).

## Caller-installed SIGHUP handler

The custom-handler tests used `tui-mockup-kit` at `bd38204140ed5aed6ef30bae5689ca4ecffbab18`.
On Linux 6.12.122, the PTY supervisor drove `sec-edgar-brick-demo --browse`
to Find (`Esc cancel`) before disconnecting separate 132×20 input and output PTYs.

A caught signal handler resets on exec. For the custom-handler trials, a
temporary threaded build used the kit's `observeCustomCaller` around this demo's
`Main.main` in the same process (`-main-is Caller.main`). It used the real CLI
argument, application code and pinned Brick runner. The caller installed its
Haskell `Catch` before terminal takeover. A separate socket let the supervisor
close the second master while the caller was in its outer `finally`.
[Kit caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/bd38204140ed5aed6ef30bae5689ca4ecffbab18/brick/test/PasteProbe.hs) · [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/bd38204140ed5aed6ef30bae5689ca4ecffbab18/test/terminal-loss.rb)

| First master closed | Observed delivery | Normal exit 129 |
|---|---|---:|
| Controlling PTY | Brick consumed the kernel HUP. A fresh HUP in caller cleanup reached the restored callback exactly once. | 80/80 |
| Other PTY | Closing the controlling master during caller cleanup delivered the kernel HUP to the callback exactly once. A blocked HUP stayed pending until the caller unblocked it. | 80/80 |

Each row covers stdin or stdout as the controlling terminal, SIGHUP blocked
or unblocked, and 20 repetitions per combination. The caller's full signal
mask matched before takeover, on entry to cleanup and after the second close.
SIGUSR2 stayed blocked as a check on an unrelated mask bit. The parent
confirmed `WIFEXITED` and code 129 in all 160 trials. The installed binary
also passed 80 back-to-back disconnects with its ordinary signal policy, in
both close orders with either controlling terminal. Every wait finished within
the eight-second deadline.

`bash ci/verify.sh` regenerated the layout, SCXML, binding manifest and user
guide byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
`node mockup/brick-traces.mjs` and its `NO_COLOR=1` run compared
all six filing scenarios at 40×10, 80×16 and 132×15 with
the generated reference. All 36 comparisons passed.

## One-shot SIGHUP on disconnect

The one-shot handler tests used `tui-mockup-kit` at `7e747c9a40747e1bc1033530d033c5aec3db9cb0`.
On Linux 6.12.122, the supervisor drove `sec-edgar-brick-demo --browse` to
Find (`Esc cancel`) on separate 132×20 input and output PTYs. A temporary threaded
test build called `observeCustomCaller CatchOnce Demo.main` in-process so the
Haskell handler was installed before the demo took over the terminal. GNU
`env` set the starting signal mask. The parent checked the callback marker,
the kernel disposition and the child's wait status independently.
[Pinned caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/7e747c9a40747e1bc1033530d033c5aec3db9cb0/brick/test/PasteProbe.hs) · [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/7e747c9a40747e1bc1033530d033c5aec3db9cb0/test/terminal-loss.rb)

| First master closed | Signal that fired the caller's handler | One callback and normal exit 129 |
|---|---|---:|
| Controlling PTY | Brick consumed the kernel HUP. A fresh HUP in caller cleanup fired the restored handler. | 80/80 |
| Other PTY | Closing the controlling master during caller cleanup supplied the kernel HUP. With HUP blocked it stayed pending until the caller unblocked it. | 80/80 |

Each row covers both choices of controlling terminal and both starting HUP
masks, repeated 20 times. After the callback, the supervisor confirmed the
default SIGHUP disposition, the original mask and no pending HUP. All 160
children exited normally with code 129 within the eight-second wait deadline.

In 80 separate controls, a second unblocked HUP after the callback terminated
the child by SIGHUP. The parent saw exactly one callback marker in each case.
The stock executable, run with its ordinary signal policy, also exited
normally with 129 in all 80 back-to-back disconnects.

`bash ci/verify.sh` regenerated the layout, SCXML, binding manifest and user
guide byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
The six filing scenarios passed at 40×10, 80×16 and 132×15 in color and with
`NO_COLOR=1` (36 comparisons against the generated reference using
`node mockup/brick-traces.mjs`).

## CatchInfo on terminal disconnect

The CatchInfo tests used `tui-mockup-kit` at `21e8613586d23241ab49d9b5c98f353d72849f0e`.
On Linux 6.12.122 the supervisor drove `sec-edgar-brick-demo --browse` to Find (`Esc cancel`) on separate 132×20 PTYs.
A temporary threaded test build installed the kit's `CatchInfo` handler around
the demo's `Main.main` before Brick took over. The parent waited for each
callback to finish before sending another SIGHUP, so ordinary signals could
not coalesce in the comparison.
[Kit probe and callback](https://github.com/black-belt-badger/tui-mockup-kit/blob/21e8613586d23241ab49d9b5c98f353d72849f0e/brick/test/PasteProbe.hs) · [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/21e8613586d23241ab49d9b5c98f353d72849f0e/test/terminal-loss.rb)

| First master closed | Deliveries to the restored caller | Normal exit 129 |
|---|---|---:|
| Controlling PTY | Brick consumed the kernel HUP. The caller received two supervisor-sent HUPs during cleanup. | 80/80 |
| Other PTY | The same callback received the kernel HUP when the controlling PTY closed, then a supervisor-sent HUP. | 80/80 |

Every callback reported `siginfoSignal=1`, `siginfoError=0` and
`siginfoSpecific=NoSignalSpecificInfo` with GHC 9.10.3 and `unix-2.8.7.0`.
Four additional `strace -f` runs covered both close orders with either PTY
controlling. They showed `SI_KERNEL` for the terminal hangup and `SI_USER`
with the supervisor's PID for each explicit send. This version of Haskell's
`SignalInfo` omits the native `si_code` field.

Each row covers both controlling endpoints and both starting HUP masks,
repeated 20 times. The parent checked the restored mask and disposition and
saw a normal exit of 129 in all 160 trials within the eight-second wait
deadline. The stock executable also exited normally with 129 in all 80
back-to-back disconnects under its ordinary signal policy.

`bash ci/verify.sh` regenerated the layout, SCXML, binding manifest and user
guide byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
All six filing scenarios passed at 40×10, 80×16 and 132×15
in color and with `NO_COLOR=1` (36 comparisons against the generated reference
using `node mockup/brick-traces.mjs`).

## CatchInfoOnce on terminal disconnect

The CatchInfoOnce tests used `tui-mockup-kit` at `0dd068915dc6d319e62dbfd3889754a925ba9733`.
On Linux 6.12.122 the supervisor opened Find (`Esc cancel`) through `sec-edgar-brick-demo --browse` on separate
132×20 PTYs. A temporary threaded build installed the kit's `CatchInfoOnce`
fixture around the demo's `Main.main`. Each child recorded one callback. The
two close orders provided independent samples of kernel and user-sent SIGHUP.

| First master closed | Delivery to the restored caller | Normal exit 129 |
|---|---|---:|
| Controlling PTY | Brick consumed the kernel HUP. A fresh supervisor-sent HUP fired the restored handler. | 80/80 |
| Other PTY | The controlling master closed in caller cleanup. Its kernel HUP fired the restored handler. | 80/80 |

Both sources yielded `siginfoSignal=1`, `siginfoError=0` and
`siginfoSpecific=NoSignalSpecificInfo` with GHC 9.10.3 and `unix-2.8.7.0`.
Four additional `strace -f` runs verified the native `SI_KERNEL` and
`SI_USER` codes, the callback record and normal process exit.

Each row covers both choices of controlling terminal and both starting HUP
masks, repeated 20 times. After delivery the parent observed the default HUP
disposition, the original mask and no pending HUP. In 80 separate controls
a second unblocked HUP terminated the child by signal with just one payload
on record. The stock executable also exited normally with 129 in all 80
back-to-back disconnects under its ordinary signal policy.
[Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/0dd068915dc6d319e62dbfd3889754a925ba9733/brick/test/PasteProbe.hs) · [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/0dd068915dc6d319e62dbfd3889754a925ba9733/test/terminal-loss.rb)

`bash ci/verify.sh` regenerated the layout, SCXML, binding manifest and user
guide byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
All six filing scenarios passed at 40×10, 80×16 and 132×15
in color and with `NO_COLOR=1` (36 comparisons against the generated reference
using `node mockup/brick-traces.mjs`).

## SIGHUP handler and effective action mask

At this check Stack and npm pinned `tui-mockup-kit` at `9bc544965deffc816a11a2b93d86343e67011984`.
On Linux 6.12.122, the PTY supervisor drove `sec-edgar-brick-demo --browse` to Find (`Esc cancel`) on separate 132×20 PTYs.
A temporary threaded build wrapped the demo's `Main.main` in the kit's
`observeMaskedCaller` fixture. It installed a Haskell `Catch` callback with
`Just {SIGUSR1, SIGTERM}` as the requested action mask.

The effective native `sa_mask` was empty immediately after installation.
The pinned `unix-2.8.7.0` implementation ignores the mask argument. The
read-only `sigaction` probe compared every member of that effective mask
before takeover, on entry to caller cleanup and after callback delivery.
Four additional syscall traces confirmed the empty mask in both close orders
with either terminal controlling. The supervisor independently checked the
caller thread's blocked-signal mask, including an unrelated blocked SIGUSR2.
[Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/9bc544965deffc816a11a2b93d86343e67011984/brick/test/PasteProbe.hs) · [Native mask probe](https://github.com/black-belt-badger/tui-mockup-kit/blob/9bc544965deffc816a11a2b93d86343e67011984/brick/test/hup-action-mask.c) · [Versioned unix source](https://hackage-content.haskell.org/package/unix-2.8.7.0/src/System/Posix/Signals.hsc)

| First master closed | Delivery to the restored caller | Normal exit 129 |
|---|---|---:|
| Controlling PTY | Brick consumed the kernel HUP. A fresh supervisor-sent HUP invoked the original callback. | 80/80 |
| Other PTY | Closing the controlling master during caller cleanup delivered the kernel HUP to the callback. With HUP blocked, delivery waited for the caller to unblock it. | 80/80 |

Each row covers both controlling endpoints and both initial HUP masks,
repeated 20 times. The stock executable also exited normally with 129 in
all 80 back-to-back disconnects under its ordinary signal policy.

`bash ci/verify.sh` regenerated the layout, SCXML, binding manifest and user
guide byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
All six filing scenarios passed at 40×10, 80×16 and 132×15
in color and with `NO_COLOR=1` (36 comparisons against the generated reference
using `node mockup/brick-traces.mjs`).

## Native SIGHUP handler and non-empty action mask

For this check Stack and npm pinned `tui-mockup-kit` to `c91d267f4b375767ca8ffe4c0eccc48d6f8758ac`. On Linux 6.12.122
the supervisor drove Find in `--browse` (confirmed by `Esc cancel`) at 132×20 before closing either PTY.

| Process under test | What was varied | Normal exit 129 |
|---|---|---:|
| Installed Brick executable | Stdin or stdout closed first, either endpoint controlling | 80/80 |
| Demo’s `Main.main` called by a native-handler fixture | Same four cases, with SIGHUP initially blocked or unblocked | 160/160 |

Each combination ran 20 times. The stock executable received back-to-back
master closes. For the restoration check a temporary threaded executable ran
the same demo entry point inside the kit’s `observeNativeCaller`. The caller
installed a C function with `sigaction` before entering Brick. The supervisor
closed the second master during caller cleanup and required normal process
exit within eight seconds. [Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/c91d267f4b375767ca8ffe4c0eccc48d6f8758ac/brick/test/PasteProbe.hs) · [PTY supervisor](https://github.com/black-belt-badger/tui-mockup-kit/blob/c91d267f4b375767ca8ffe4c0eccc48d6f8758ac/test/terminal-loss.rb)

The fixture checked the original function pointer, `SA_RESTART`, and exactly
`{SIGUSR1, SIGTERM}` in `sa_mask` before takeover, on return to caller cleanup,
and after delivery. The native handler ran once and observed both signals
blocked while executing. With the controlling PTY closed first, Brick consumed
the kernel HUP and the fixture received a fresh supervisor-sent HUP. With the
peer closed first, the controlling close delivered the kernel HUP to the
restored handler. The caller thread also recovered its original blocked-signal
mask, including SIGUSR2. [Native mask and callback checks](https://github.com/black-belt-badger/tui-mockup-kit/blob/c91d267f4b375767ca8ffe4c0eccc48d6f8758ac/brick/test/hup-action-mask.c)

`bash ci/verify.sh` regenerated the four artifacts byte-for-byte, passed the
Haskell tests and built the source distribution. `npm --prefix mockup test`
and `bash mockup/terminal-test.sh --generated` passed. All six filing scenarios passed at 40×10, 80×16 and 132×15 (36 comparisons)
using `node mockup/brick-traces.mjs` in color and with `NO_COLOR=1`.

## Native SA_SIGINFO on PTY disconnect

For this check Stack and npm pinned `tui-mockup-kit` to `00f2caa1c380d17da678934009a447ee168f8329`. The Linux
PTY supervisor drove Find (`--browse`, then `/`) at 132×20.
A temporary threaded executable ran the demo’s `Main.main` inside the kit’s
`observeNativeInfoCaller` so the C handler was installed in the same process
before Brick took over. [Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/00f2caa1c380d17da678934009a447ee168f8329/brick/test/PasteProbe.hs)

| First master closed | What the restored handler read from `siginfo_t` | Normal exit 129 |
|---|---|---:|
| Controlling PTY | Brick consumed the physical hangup. The supervisor’s fresh SIGHUP produced `SI_USER`. | 80/80 |
| Other PTY | The controlling close during caller cleanup produced `SI_KERNEL`. After the first callback, a supervisor-sent SIGHUP produced `SI_USER` in the same handler. | 80/80 |

Each row covers both controlling endpoints and SIGHUP initially blocked or
unblocked, with 20 repetitions per combination. The fixture checked the original
`sa_sigaction` pointer, `SA_SIGINFO | SA_RESTART`, and exactly `{SIGUSR1, SIGTERM}`
in `sa_mask` before takeover, on return to caller cleanup, and after delivery.
On every call the handler observed both signals blocked. Every `SI_USER` delivery
identified the supervisor by PID and real UID. The supervisor also verified the
caller thread’s restored signal mask, including an unrelated blocked SIGUSR2.
[Native callback](https://github.com/black-belt-badger/tui-mockup-kit/blob/00f2caa1c380d17da678934009a447ee168f8329/brick/test/hup-action-mask.c) · [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/00f2caa1c380d17da678934009a447ee168f8329/test/terminal-loss.rb)

The stock executable exited normally with 129 in all 80 back-to-back disconnects,
covering stdin-first and stdout-first closure with either terminal controlling.
The supervisor checked the child’s wait status and enforced an eight-second exit timeout.

`bash ci/verify.sh` regenerated the layout, SCXML, binding manifest and user
guide byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
All six filing scenarios passed at 40×10, 80×16 and 132×15, in color and
with `NO_COLOR=1` (36 Brick-to-reference comparisons with `node mockup/brick-traces.mjs`).

## One-shot native SIGHUP on PTY disconnect

For this check Stack and npm pinned `tui-mockup-kit` to `d833140002bd1d6b8a1c7da39e7edf438b28a168`. On Linux 6.12.122
the supervisor drove Find (`--browse`, then `/`) at 132×20 with separate input and
output PTYs. A temporary threaded executable ran the demo’s `Main.main`
inside the kit’s `observeNativeInfoOnceCaller` so Brick inherited the native
handler in the same process. [Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/d833140002bd1d6b8a1c7da39e7edf438b28a168/brick/test/PasteProbe.hs)

| First master closed | Single delivery to the restored caller | Normal exit 129 |
|---|---|---:|
| Controlling PTY | Brick consumed the physical hangup. The supervisor’s fresh SIGHUP produced `SI_USER`, with its PID and real UID. | 80/80 |
| Other PTY | Closing the controlling terminal in caller cleanup produced `SI_KERNEL`. An initially blocked SIGHUP stayed pending until the caller unblocked it. | 80/80 |

Each row covers stdin or stdout as controlling terminal and SIGHUP initially
blocked or unblocked, with 20 repetitions per combination. Before takeover and
at caller cleanup, the fixture checked the original `sa_sigaction` pointer,
`SA_SIGINFO | SA_RESETHAND`, and the exact `sa_mask` of `{SIGUSR1, SIGTERM}`.
Both signals remained blocked inside the callback. A read-only `sigaction`
query saw `SIG_DFL` on callback entry and another confirmed it after delivery.
[Native callback](https://github.com/black-belt-badger/tui-mockup-kit/blob/d833140002bd1d6b8a1c7da39e7edf438b28a168/brick/test/hup-action-mask.c)

The stock executable exited normally with 129 in all 80 back-to-back disconnects
across both close orders and controlling endpoints. In 80 separate controls
the supervisor sent a second unblocked SIGHUP after the reset. All 80 children
terminated by SIGHUP with exactly one callback recorded. The supervisor checked
the actual child wait status in both sets of runs. [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/d833140002bd1d6b8a1c7da39e7edf438b28a168/test/terminal-loss.rb)

`bash ci/verify.sh` regenerated the layout, SCXML, binding manifest and user
guide byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
All six filing scenarios passed at 40×10, 80×16 and 132×15 in color and
with `NO_COLOR=1` (36 comparisons with `node mockup/brick-traces.mjs`).

## Caller mask at PTY disconnect

For this check Stack and npm pinned `tui-mockup-kit` to `876786822792e3c78f12333573c7dbf2f30b1445`. The supervisor drove
Find (`--browse`, then `/`) at 132×20 on separate input and output PTYs.
For the caller tests, a temporary threaded executable ran the demo’s `Main.main`
inside the pinned kit’s native one-shot SIGHUP fixture. At each checkpoint the
caller reported its full thread mask before waiting for acknowledgement.
[Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/876786822792e3c78f12333573c7dbf2f30b1445/brick/test/PasteProbe.hs) · [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/876786822792e3c78f12333573c7dbf2f30b1445/test/terminal-loss.rb)

| Check | Result on Linux 6.12.122 |
|---|---|
| Installed executable, stdin-first and stdout-first, either endpoint controlling | 80/80 normal exits with status 129 |
| Caller-installed one-shot handler, both orders and controlling endpoints, HUP initially blocked or unblocked | 160/160 normal exits with status 129 |
| Second unblocked SIGHUP after the one-shot reset | 80/80 children terminated by SIGHUP with exactly one callback recorded |

Each combination ran 20 times. When the controlling master closed first, the
restored callback reported `SI_USER` for the supervisor’s fresh HUP. When it
closed second, the callback reported `SI_KERNEL` for the physical hangup.
Both SIGUSR1 and SIGTERM were blocked in the callback, and its disposition
had already reset to `SIG_DFL`. [Native callback checks](https://github.com/black-belt-badger/tui-mockup-kit/blob/876786822792e3c78f12333573c7dbf2f30b1445/brick/test/hup-action-mask.c)

`bash ci/verify.sh` regenerated the TUI Studio layout, SCXML, binding manifest
and user guide byte-for-byte, passed the Haskell tests and built the source
distribution. `npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
All six filing scenarios passed at 40×10, 80×16 and 132×15 in color and
with `NO_COLOR=1` (36 comparisons with `node mockup/brick-traces.mjs`).

## PTY disconnect with SIGINT already blocked

For this check Stack and npm pinned `tui-mockup-kit` to `5124f1599d682b499b60bd89be515a7800a1e6c0`. On Linux
6.12.122 with GHC 9.10.3, the PTY supervisor entered Find (`--browse`, then `/`)
at 132×20. GNU `env` blocked SIGINT and SIGUSR2 before exec. We ran each
combination of close order (stdin first or stdout first), controlling endpoint
(stdin or stdout), and initial SIGHUP mask (blocked or unblocked) 20 times.

The installed executable exited normally with status 129 in all 160 trials.
For the checkpoint checks, a temporary executable wrapped the same demo
`Main.main` with the kit’s native one-shot SIGHUP caller. After the first PTY
closed, the supervisor waited for caller cleanup before closing the second.
All 160 caller trials also exited normally with 129. The supervisor compared
the complete mask reported by the caller thread at all 800 checkpoints.
[Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/5124f1599d682b499b60bd89be515a7800a1e6c0/brick/test/PasteProbe.hs) · [PTY assertions](https://github.com/black-belt-badger/tui-mockup-kit/blob/5124f1599d682b499b60bd89be515a7800a1e6c0/test/terminal-loss.rb)

| Checkpoint | SIGHUP initially unblocked | SIGHUP initially blocked |
|---|---:|---:|
| Before takeover | `0x802` | `0x803` |
| Caller cleanup after first close | `0x802` | `0x803` |
| Second master closed | `0x802` | `0x803` |
| Caller enables SIGHUP delivery | `0x802` | `0x802` |
| Callback completed | `0x802` | `0x803` |

The caller temporarily unblocked SIGHUP during delivery and restored its
original mask afterward. SIGINT and SIGUSR2 stayed blocked at every checkpoint.

`bash ci/verify.sh` regenerated the four artifacts byte-for-byte, passed the
Haskell tests and built the source distribution. `npm --prefix mockup test`
and `bash mockup/terminal-test.sh --generated` passed. `node mockup/brick-traces.mjs`
compared Brick with the generated player. All six filing scenarios passed at 40×10, 80×16 and 132×15 in color and
with `NO_COLOR=1` (36 Brick-to-player comparisons).

## PTY disconnect with SIGINT already blocked and pending

For this check Stack and npm pinned `tui-mockup-kit` to `bb53283f4f7866db499c0d52a70e805552b1f91b`.
On Linux 6.12.122 with GHC 9.10.3, the launcher blocked SIGINT and SIGUSR2,
sent one SIGINT to its own PID, and exec'd the demo. The supervisor entered
Find (`--browse`, then `/`) at 132×20. With the installed executable live,
the SIGINT bit was set in both `SigBlk` and `ShdPnd` before the first close.

The supervisor closed stdin first or stdout first, with either PTY controlling
and SIGHUP initially blocked or unblocked. Each of the eight combinations ran
20 times. The parent recorded 160 normal exits with status 129 for the installed
executable. A second set of 160 trials wrapped the demo’s `Main.main` in the
kit’s native one-shot SIGHUP fixture, closed the second PTY during caller
cleanup, and also exited normally with 129 in every case.
[PTY supervisor](https://github.com/black-belt-badger/tui-mockup-kit/blob/bb53283f4f7866db499c0d52a70e805552b1f91b/test/terminal-loss.rb) · [Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/bb53283f4f7866db499c0d52a70e805552b1f91b/brick/test/PasteProbe.hs)

The caller sampled its complete signal mask and pending SIGINT before
waiting at each checkpoint for the supervisor’s acknowledgement. All 800 samples matched.

| Checkpoint | SIGHUP initially unblocked | SIGHUP initially blocked | SIGINT |
|---|---:|---:|---|
| Before takeover | `0x802` | `0x803` | Pending |
| Caller cleanup after first close | `0x802` | `0x803` | Pending |
| Second master closed | `0x802` | `0x803` | Pending |
| Caller enables SIGHUP delivery | `0x802` | `0x802` | Pending |
| Callback completed | `0x802` | `0x803` | Pending |

The caller temporarily cleared only the SIGHUP mask bit to allow delivery.
SIGINT remained blocked and pending even after the callback completed.

`bash ci/verify.sh` regenerated the layout, SCXML, bindings and guide
byte-for-byte, ran the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
The Brick comparisons used the generated player in color and with `NO_COLOR=1`.
All six filing scenarios passed at 40×10, 80×16 and 132×15 (36 comparisons with
`node mockup/brick-traces.mjs`).

## PTY disconnect with SIGINT pending on the caller thread

Stack and npm pin `tui-mockup-kit` to `81463a64288412545d6070285c04537e13c10de5`. On Linux
6.12.122 with GHC 9.10.3, the supervisor entered Find (`--browse`, then `/`)
at 132×20. A single-threaded launcher inherited blocked SIGINT and SIGUSR2,
called `raise(SIGINT)` and exec'd the installed executable. On the live screen
SIGINT was blocked and pending on the leader thread alone. Closing stdin
first or stdout first produced 160 normal exits with status 129 across both
choices of controlling PTY and both initial SIGHUP masks (20 trials each).

For the checkpoint checks, the kit probe raised SIGINT once on a bound OS
thread before calling the demo’s `Main.main` inside the native one-shot SIGHUP
fixture. The supervisor closed the second master during caller cleanup. These
160 runs also exited normally with 129. All five checkpoints in each run
reported the same caller TID. In all 800 samples, the caller reported SIGINT
pending, its private `SigPnd` bit was set, the process-wide `ShdPnd` bit
was clear, and no other live thread inspected had SIGINT pending.
[Caller fixture](https://github.com/black-belt-badger/tui-mockup-kit/blob/81463a64288412545d6070285c04537e13c10de5/brick/test/PasteProbe.hs) · [Queue and exit checks](https://github.com/black-belt-badger/tui-mockup-kit/blob/81463a64288412545d6070285c04537e13c10de5/test/terminal-loss.rb)

| Checkpoint | Full mask with SIGHUP initially unblocked | Full mask with SIGHUP initially blocked |
|---|---:|---:|
| Before takeover | `0x802` | `0x803` |
| Caller cleanup after first close | `0x802` | `0x803` |
| Second master closed | `0x802` | `0x803` |
| Caller enables SIGHUP delivery | `0x802` | `0x802` |
| Callback completed | `0x802` | `0x803` |

`bash ci/verify.sh` regenerated the layout, SCXML, bindings and guide
byte-for-byte, passed the Haskell tests and built the source distribution.
`npm --prefix mockup test` and `bash mockup/terminal-test.sh --generated` passed.
All six filing scenarios passed at 40×10, 80×16 and 132×15 in color and
with `NO_COLOR=1` (36 comparisons with `node mockup/brick-traces.mjs`).
