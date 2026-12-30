# One terminal player for two Haskell designs

**30 December 2026 · [SEC/EDGAR #13](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/13) · [Ollama #6](https://github.com/black-belt-badger/ollama-brick-demo/issues/6)**

**The fourth file works.** The player can run either walkthrough from a
directory containing four files. The only application-specific input it
needs at startup is the path to [`bindings.json`](generated/bindings.json).
Switching applications requires no JavaScript changes, plugin or build.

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
| [`bindings.json`](generated/bindings.json) | [Bindings.hs](../design/Bindings.hs) and the shared [Manifest.hs](../design/Manifest.hs) | How does this key reach that chart, and where does its snapshot appear? |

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

## Version 1 contract

The root carries `version: 1`, sibling filenames `board` and `chart`, and
an array of `scenes`. Each non-final active leaf has exactly one scene.
Compound ancestors can supply transitions. Final completion exits the player.

* **Input.** Each scene declares `state`, `keys`, `paste` and `views`. A key
  is a printable ASCII character, a supported named key or the `text`
  fallback. Exact keys win. Unmapped input is ignored. `sendKey` includes
  the character as event data. Bracketed paste is either `ignore` or
  `text`. The latter uses only the text fallback, so a pasted newline
  cannot submit a form. Without bracketed paste the terminal may deliver
  pasted characters as ordinary keystrokes.
* **Order.** The [driver](../mockup/terminal.mjs) queues decoded input.
  The [player](../mockup/preview.mjs) reads the current leaf when delivering
  each key, then waits for the chart to settle. A fast `/q` therefore enters
  `q` in Find. Resize reads the same snapshot without dispatching an event.
* **Layout.** Each view names a Studio template and lists ordered slots.
  The first template fitting both dimensions wins. A template inherits
  the board viewport when it omits one. At 132 × 15 EDGAR's wide view
  fits even though the 80 × 16 view is too tall. Below the common minimum
  for that bundle only Ctrl+C and resizing remain available.
* **Slots.** Each render starts with a fresh layout. `source` names a
  snapshot field. `target` names a unique node ID where needed. A slot can
  insert a fragment before a later slot fills an input inside it.

| Operation | Effect |
| --- | --- |
| `text`, `right` | Set node text or the right side of a bar, with a declared suffix for the bar. |
| `flag` | Use the node's `checked` label for true or 1. Otherwise retain its example text. |
| `select` | Map a snapshot value to one list index and an optional matching pane title. |
| `copy` | Copy a bar or the title and contents of a pane from another Studio template. |
| `pane`, `label` | Read a named pane fragment or a label from the board's `player` map. |
| `content` | Look up a list of items by snapshot value. Optionally keep tagged items and append another fragment. |
| `input` | Fill the unique input in the composed layout from a string field. |

For example, compact Find selects a card by `selected`, retains items tagged
`keepOnFind` and appends `compactFind`. It fills the input from `query` and,
on a miss, changes the hint. The YAML supplies even the spacer. Ollama's
wide pause needs only `right`, `text` and three `flag` slots. The price and
the meaning of an incomplete response stay in the Haskell design.

These are local conventions. Studio still renders its static examples
independently. The manifest contains no code, general expressions or
module paths. **Use trusted local bundles only.** SCXML still evaluates
ECMAScript expressions. The preflight restricts elements to the examples'
single-leaf vocabulary and checks references, key/event coverage, slot
types and viewport ordering. It runs a disposable chart and renders
sample layouts. It cannot prove a guard correct, verify every future
snapshot or establish that a bundle is safe to run.

## Reproduce the checks

Run in either checkout after setup. Stack is needed for generation and
tmux for the terminal checks. The first command intentionally refreshes
the four text artifacts. The second uses temporary copies.

```sh
stack exec runghc -- -Wall -Werror -idesign design/Generate.hs docs/generated
bash design/check.sh
./play --generated --check
npm --prefix mockup test
bash mockup/terminal-test.sh --generated
bash mockup/terminal-test.sh --generated --mono
```

From SEC run `bash mockup/check-shared.sh ../ollama-brick-demo`. From Ollama
run `bash mockup/check-shared.sh ../sec-edgar-brick-demo`. The
[cross-check](../mockup/check-shared.sh) compares the common sources, stages
the other demo's four files, then runs its shell acceptance test in a
private terminal against **this** installation. No JavaScript from the
other demo is loaded. Each repository carries the same player and Haskell
writer so it works alone. Run this comparison after changes to either
copy. A separately versioned distribution would remove that maintenance risk.

[Contract tests](../mockup/bindings.test.mjs) change a physical key in JSON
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
