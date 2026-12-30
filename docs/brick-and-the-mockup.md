# From a playable specification to Brick

**Follow-up.** [The Haskell experiment](haskell-ui-model.md) keeps this
original board and chart as a control. Run `./play --generated` to compare the
generated board, chart and [color roles](color-in-the-terminal.md).

**Research and decision · 30 December 2026 · [Issue #5](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/5)**

**Try [the mockup](../README.md#play-the-mockup) first.** Press Down once.
Did you find the original annual report? Can you see the amendment, tell
which one is selected and quote the right accession? Now press `/`, `q`,
Enter. Resize the terminal and press Esc. You should be back at the same
original. This small task exercises layout, focus, history, validation and
identity. A screenshot alone can hide a failure in any of the last four.

![Original and amendment side by side in 132 columns](mockups/wide.png)

## Decision for this experiment

Use [TUI Studio](https://github.com/marcus/tui-studio/tree/001147d099c9cede141bc9468d344c679a4ffe71)
for cells, [SCXML](https://www.w3.org/TR/scxml/) for input behavior and
[JSON examples](mockups/traces.json) for independent expectations.
The [binding manifest](binding-manifest.md) tells the [shared player](https://github.com/black-belt-badger/tui-mockup-kit/blob/1c19135e98397b96183c9980aaa2c3d830add3e8/player/preview.mjs)
how to connect the two specifications. Keep this design lab optional and separate from
the Haskell executable. No network, SEC data, browser or server is needed
during play.

| Choice | What it buys | What we own |
| --- | --- | --- |
| [Studio YAML](mockups/filings.tui.yaml) | Reviewable screens, reusable YAML anchors, actual character cells, ANSI and SVG from the same layout | Finite templates, width budgets, identity labels and bindings |
| [SCXML](mockups/filings.scxml) via [scxmljs](https://scxmljs.tinyactors.dev/docs/getting-started/) | Hierarchical modes, guarded transitions, history and an inspectable data model | Event vocabulary, query policy and a bounded fixture |
| [Node terminal driver](https://github.com/black-belt-badger/tui-mockup-kit/blob/1c19135e98397b96183c9980aaa2c3d830add3e8/player/terminal.mjs) | Direct use of both JavaScript APIs, terminal input and resize, no second renderer | Key decoding, paste policy, cleanup and fitting a reviewed template to the terminal |
| [Trace and frame tests](../mockup/test.mjs) | The same key sequences check state, text, selected record and available actions | Independent expected values including missing information |

The Studio board has its own navigation. A statechart has no intrinsic
screen. The manifest supplies the link. A second handwritten screen in a
different TUI library would make edits to the YAML invisible to the player.
A full compiler from either language would commit us to a much larger
compatibility problem before testing the interaction.

### What happens on a keystroke

1. The driver turns terminal input into one named key or `char` plus a
   payload. It serializes events and waits for the interpreter to settle.
   Bracketed paste contributes printable input only inside Find. A terminal
   without bracketed paste may send pasted text as ordinary commands.
2. The chart owns movement, hit/miss, cancel and quit. On entry to a browse
   row it records that row’s name in `selected`. In Find the active leaf
   is `editing` or `noMatch`. The stored name supplies context for rendering,
   and shallow history restores the browse row on Esc. Leaving Find clears
   the draft. There is no independent JavaScript search.
3. The projection uses the selected row’s list index, the active leaf’s
   content and the current query. In wide Browse the two annual rows get
   reciprocal comparisons. The 8-K has no primary filename in the sample.
   During Find the field replaces the detail or comparison. In compact
   Find the issuer, position and accession stay visible.
4. Studio compiles the chosen layout to cells and ANSI. A resize reprojects
   the same session without sending a navigation command. The first fitting
   rectangle wins, centered with any spare space left unused.

| Minimum columns × rows, in order | Projection |
| --- | --- |
| 132 × 15 | List beside comparison, detail or Find |
| 80 × 16 | List above detail or Find |
| 40 × 10 | One record or compact Find |
| Smaller | Resize notice, preserve state, Ctrl+C still exits |

Height matters. At 131 × 15 the compact card is the only one that fits.
The [original overflow experiment](mockups/README.md#read-the-screen)
shows why blindly cropping an identifier is unsafe. The next design could
use extra height for more records. [Data-dependent views](typed-views.md)
remain a separate proposal.

**Limit of the join.** The extra `player` map, pane IDs and `keepOnFind`
markers in the YAML are conventions of this repository. Studio renders the
eight named snapshots independently. Our code reuses their parts and
the extra templates. The titles, row names and list indexes are coupled.
Edit the YAML for appearance, the chart for behavior and the traces for the
intended contract. Restart the player after changes. Adding a filing also
requires changing the fixture-specific mapping and tests. Never model a
production feed with an SCXML state per record. Keep a collection and a
selected accession as data. Use trusted local files only, since the chart
contains executable ECMAScript expressions.

## Finding the Brick examples

The likely list is [Brick’s Featured Projects and extension table](https://github.com/jtdaugherty/brick#featured-projects).
There are three kinds of examples when you include the
[example programs](https://github.com/jtdaugherty/brick/tree/2.9/programs).
Applications show workflows, small programs isolate behavior and external
libraries provide additional widgets. The latter are ordinary Haskell
dependencies linked at build time. There is no plugin installation step in
this design.

### Application gallery

These are observations from project documentation and illustrations.
The next section records the programs actually run.

| Open the example | Inspect this interaction | EDGAR lesson |
| --- | --- | --- |
| [hledger-ui](https://hledger.org/ui.html) and its [1.43 manual](https://hledger.org/1.43/hledger-ui.html) | Drill from an account into a register and return | Keep a meaningful way back. A preview avoids a drill-down for a fact the reader always needs. |
| [hledger-iadd screencast](https://github.com/hpdeifel/hledger-iadd) | Guided entry, completion and undo | Consider completion for long form vocabularies. Measure errors before adding another mode. |
| [bhoogle](https://github.com/andrevdm/bhoogle) | Enter gives focus to results, Tab takes a different search path, results have their own keys | State where focus goes after a hit. Distinguish jumping to a result from filtering the list. |
| [Matterhorn](https://github.com/matterhorn-chat/matterhorn) and [keybindings](https://github.com/matterhorn-chat/matterhorn/blob/develop/docs/keybindings.md) | Concurrent navigation areas, text entry and per-mode actions | Reserve printable keys for the current editor. Derive help from the active bindings. |
| [bollama screens](https://github.com/andrevdm/bollama) | Different screens for conversation, models and running processes | Give different tasks distinct views while keeping common commands predictable. |
| [viewprof](https://github.com/maoe/viewprof) | Multiple ways of inspecting the same profiling data | Use a task-specific projection and keep the selected entity identifiable across projections. |

### What ran on our toolchain

The [repository snapshot](../stack.yaml) selects
[LTS 24.67](https://github.com/commercialhaskell/stackage-snapshots/blob/master/lts/24/67.yaml),
GHC 9.10.3, [Brick 2.9](https://www.stackage.org/lts-24.67/package/brick-2.9),
Vty 6.4, vty-crossplatform 0.4.0.0, vty-unix 0.2.0.0,
vty-windows 0.2.0.3 and text-zipper 0.13. The starter currently depends
only on `base`. The [2.9 package description](https://github.com/jtdaugherty/brick/blob/2.9/brick.cabal)
lists the public modules and demo flag. Its program directory has 31
Haskell examples. I built five from that tag in a disposable Stack project
and exercised them in a 104 × 32 Linux pseudo-terminal. Esc exited all five.

| Upstream source | Input | Observed result |
| --- | --- | --- |
| [TabularListDemo](https://github.com/jtdaugherty/brick/blob/2.9/programs/TabularListDemo.hs) | Down, Right | Row 1 / col 1 became Row 2 / col 2. Our reader only needs row movement. |
| [EditDemo](https://github.com/jtdaugherty/brick/blob/2.9/programs/EditDemo.hs) | `abc`, Tab, `xyz` | The two editors retained separate values. |
| [FormDemo](https://github.com/jtdaugherty/brick/blob/2.9/programs/FormDemo.hs) | `abc`, Tab, `xyz` | Name retained `abc` and the mailing address received `xyz`. |
| [ViewportScrollDemo](https://github.com/jtdaugherty/brick/blob/2.9/programs/ViewportScrollDemo.hs) | Down twice | The first visible line moved from 1 to 3. |
| [CustomKeybindingDemo](https://github.com/jtdaugherty/brick/blob/2.9/programs/CustomKeybindingDemo.hs) | `+` | The counter rose from 0 to 1. The screen identified the handled key and showed the bindings. |

Reproduce outside this checkout with Stack 3.11.1. The initial fetch and
build need network access. Substitute any built executable in the last line.

```sh
lab=$(mktemp -d)
cd "$lab"
git clone --depth 1 --branch 2.9 https://github.com/jtdaugherty/brick.git brick
git -C brick rev-parse HEAD  # 13fc9ede648de359366ed1d2b865fbd847fb2dc5
cat >stack.yaml <<'YAML'
snapshot: lts-24.67
compiler: ghc-9.10.3
packages: [brick]
flags:
  brick:
    demos: true
YAML
stack build -j 3 brick:brick-edit-demo brick:brick-tabular-list-demo \
  brick:brick-custom-keybinding-demo brick:brick-form-demo brick:brick-viewport-scroll-demo
stack exec brick-tabular-list-demo
```

## What maps to Brick 2.9?

The [matching guide](https://github.com/jtdaugherty/brick/blob/2.9/docs/guide.rst)
is the reference for rendering and event handling. The following is a
handoff plan. No EDGAR screen has been implemented in Brick.

| Specification concern | Brick building blocks | Design still required |
| --- | --- | --- |
| Root, bars, split, padding, borders | [Core](https://github.com/jtdaugherty/brick/blob/2.9/src/Brick/Widgets/Core.hs), `vBox`, `hBox`, `padLeft`, `hLimit`, `vLimit`, `Border`, `Center` | Allocate fixed chrome first. Give remaining space to flexible children. Read `availWidthL` and `availHeightL` from the local rendering context for the split. Studio coordinates are examples. |
| Identity, selection, missing values | `AttrMap`, `Themes`, `withAttr`, text and borders | Keep a visible `>`, explicit date labels and “unavailable” in monochrome. Avoid styling that carries the only evidence of focus. |
| Rows and aligned headers | [List](https://github.com/jtdaugherty/brick/blob/2.9/src/Brick/Widgets/List.hs), `renderList`, `listSelectedElement`, [Table](https://github.com/jtdaugherty/brick/blob/2.9/src/Brick/Widgets/Table.hs) and `alignColumns` | Use the same column widths for header and row. A standalone table lays out cells. A list supplies selection and scrolling. Keep rows a known height. |
| Passive preview | Derive it from the selected element during `appDraw`. Use a named viewport for genuinely long detail. | Avoid a second mutable selected filing or a second tab stop. Do not wrap a scrolling list in a competing vertical viewport. |
| One-line Find | [Edit](https://github.com/jtdaugherty/brick/blob/2.9/src/Brick/Widgets/Edit.hs), `editor` with `Just 1`, `renderEditor` and Vty paste events | Route by mode first. Intercept Enter and Esc. Filter character set, length, paste and editor motion for parity. A line limit alone does not implement Find. |
| Multiple input controls later | [Focus](https://github.com/jtdaugherty/brick/blob/2.9/src/Brick/Focus.hs), `focusRingCursor` and [Forms](https://github.com/jtdaugherty/brick/blob/2.9/src/Brick/Forms.hs) | Use a ring only for interactive fields. Keep invalid drafts separate from validated values. `invalidFields` and `allFieldsValid` support form feedback. |
| Keys and help | [Keybindings](https://github.com/jtdaugherty/brick/tree/2.9/src/Brick/Keybindings) config, dispatcher, normalization and pretty printing | Scope conflicts and help to the current mode. An unconditional global `q` handler breaks the trace. Start with a short explicit dispatch table. |
| Session, completion, resize | [Main](https://github.com/jtdaugherty/brick/blob/2.9/src/Brick/Main.hs), `App`, `BrickEvent`, `EventM`, `halt` | Convert Vty events to semantic actions. Keep a pure transition function for tests. Reflow on resize without recreating the editor. |
| Future data or background changes | [BChan](https://github.com/jtdaugherty/brick/blob/2.9/src/Brick/BChan.hs), `AppEvent`, cache invalidation | Bound the queue, reject stale replies and preserve the selected accession. Keep this offline experiment synchronous. |

**A semantic trap found in the source.** Starting on the November 2025
10-K, submit `10-K`. The specified result is still that filing. Brick’s
[`listFindBy`](https://github.com/jtdaugherty/brick/blob/2.9/src/Brick/Widgets/List.hs#L583-L615)
starts *after* the selection and wraps. It would take us to the prior year.
Use `listFindFirst` with a case-insensitive exact predicate and `listMoveTo`
on `Just (index, row)`. On `Nothing` keep the draft, error and selection.
Both searches are linear. For a much larger collection the index must
preserve the same display order. Likewise, passing every key to
`handleListEvent` enables extra page movement. Decide separately whether
to add those commands to the contract.

## Additional packages tested

The upstream table lists four. I also looked for `brick-` package names in
the local Hackage index and checked eight releases against the same snapshot
in an isolated project. None of these eight is in that snapshot. The table
distinguishes actual builds from rejected dependency plans. No bounds were
relaxed. A successful build establishes compatibility for this experiment,
with no claim about interaction quality or long-term maintenance.

| Package and version | Result | Relevance to this design |
| --- | --- | --- |
| [brick-panes 1.0.5.1](https://hackage.haskell.org/package/brick-panes-1.0.5.1) | Built | Composition and isolation of independent panes. Revisit for several live regions with separate state. |
| [brick-skylighting 1.0](https://hackage.haskell.org/package/brick-skylighting-1.0) | Built | Syntax highlighting for a possible source inspector. Plain filing metadata gains little. |
| [brick-tabular-list 2.2.0.17](https://hackage.haskell.org/package/brick-tabular-list-2.2.0.17) | Built | Grid and Mixed widgets, headers and the possibility of fetching visible rows. Worth a spike for large, cell-oriented tables. Distinct from Brick’s bundled TabularListDemo. |
| [brick-list-skip 0.1.1.18](https://hackage.haskell.org/package/brick-list-skip-0.1.1.18) | Built | Skip non-selectable entries such as group headers. Keep the four filings directly selectable. |
| [brick-filetree 0.1.0.3](https://hackage.haskell.org/package/brick-filetree-0.1.0.3) | Compilation failed | `FileTree/Internal/Render.hs:38` needs an `IsString AttrName` instance for `"flaggedItemAttr"`. A filesystem tree also has different semantics from filing relationships. |
| [brick-calendar 0.2.0.0](https://hackage.haskell.org/package/brick-calendar-0.2.0.0) | Plan rejected | Requires Brick `>=2.8.3 && <2.9` and an older `text`. The reader only displays dates. |
| [brick-dropdownmenu 0.1.0](https://hackage.haskell.org/package/brick-dropdownmenu-0.1.0) | Plan rejected | Requires Brick `>=0.35 && <0.42`. A form jump does not require a menu. |
| [brick-list-search 0.1.2.2](https://hackage.haskell.org/package/brick-list-search-0.1.2.2) | Plan rejected | Requires Brick `>=1.5 && <1.7`, among other bounds. The core first-match operation suffices. |

To repeat in a fresh directory, make a `stack.yaml` with the same snapshot
and compiler as above, `packages: []` and `extra-deps: [brick-panes-1.0.5.1]`.
Run `stack build brick-panes`. Substitute each release and package name in
turn. For the last three use `stack build --dry-run PACKAGE` to inspect the
plan. Recheck on any resolver change. The survey is scoped to the upstream
list and those package names, so libraries with unrelated names and
unpublished widgets may offer other options.

## Carrying the specifications across

Keep the first Brick experiment small. Use core list, layout and text with
one selection. Add the editor only if testing justifies Find. No extension
is required for this task.

* **Read.** Treat YAML as reviewed examples of what must fit. Brick allocates
  widgets by context and growth policy. Compare identities, row order,
  missing values, actions, cursor and region boundaries across renderers.
  The current byte comparison is useful inside Studio. Different ANSI
  sequences and border glyphs can express the same screen in Brick.
* **Write.** Replay the JSON sequences through a pure Haskell reducer. Map
  fixed chart row names to accession keys. Verify input owner, draft,
  selected accession and termination after every event. Keep SCXML as an
  executable reference during migration. There is no automatic conversion
  to `EventM` here.
* **Integration.** [Brick’s render test](https://github.com/jtdaugherty/brick/blob/2.9/tests/Render.hs)
  shows `renderWidget` at a specified region and mock Vty output. Check
  semantic content there, then send real keys through a pseudo-terminal to
  catch decoding, resize and cleanup errors. Include a human task trial for
  mistakes that a deterministic script cannot notice.
* **Other tools.** [Salt and Mono](mockups/README.md#give-the-field-focus)
  help review structure and wording. A state diagram helps explain history.
  Gherkin can name user goals, Quint can explore invariants over a bounded
  model and VHS or asciinema can demonstrate a path. See the [notation
  survey](mockup-languages.md) for alternatives. A recording alone will
  never tell us which other inputs were legal.

### Evidence and remaining work

After [setup](../README.md#play-the-mockup), run from the repository root.

```sh
npm --prefix mockup test
bash mockup/terminal-test.sh
bash ci/verify.sh
git diff --exit-code -- sec-edgar-brick-demo.cabal stack.yaml.lock
```

The first command runs eight checks on the original, including six traces with 54 steps
at three sizes, equivalence to all eight named Studio examples and boundary
cases including a full query. It repeats them on the generated board and
adds a color check. The [terminal check](../mockup/terminal-test.sh)
uses a private tmux socket, bracketed paste, real key sequences, resize below
the minimum and back, and compares terminal settings across exit. The
existing Stack checks cover the starter and source distribution. They do
not install the design tools. Tested locally on Linux with Node 24.22.3
and npm 11.19.1. Cross-terminal escape timing, international input, screen
readers, changing datasets and actual analyst performance remain open.
