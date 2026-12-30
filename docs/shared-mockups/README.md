# How much of two terminal mockups can we share?

**Follow-up.** The [fourth artifact experiment](../binding-manifest.md)
now runs both demos without application-specific JavaScript in the player.
The measurements and rehearsal below describe the earlier extraction at
its pinned revisions.

**Feasibility study · 30 December 2026 · [SEC #12](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/12) · [Ollama #5](https://github.com/black-belt-badger/ollama-brick-demo/issues/5)**

**Share the terminal player first. Give it a small Haskell library for
authoring and checking the design.** Keep the two existing execution
engines behind that player. A person designing the next demo should be able
to describe a task in Haskell, run one generator, then type `./play`. A
reader should be able to play the checked-in output without installing GHC.

We tried both extractions in temporary copies. One driver ran both demos.
A single Haskell module reproduced every shipped YAML, SCXML and guide byte
for byte. The player paid for itself in code size. The Haskell module has
a different justification. It gives the projects one place to handle
types, validation, escaping and drift between behavior and help.

## The measured result

The starting points are [SEC at 0da1208](https://github.com/black-belt-badger/sec-edgar-brick-demo/tree/0da12080ac4e5e8e844c7e97add59844b114bbfb)
and [Ollama at b79cfe3](https://github.com/black-belt-badger/ollama-brick-demo/tree/b79cfe3b75bf0354bf5d3560d818fb333c39f554).
Both are working design branches. No migration or package release is implied.

| Authored source | SEC before → local after | Ollama before → local after | Shared once | Total before → after |
| --- | ---: | ---: | ---: | ---: |
| Haskell model and generator | 442 → 415 | 390 → 368 | 78 | 832 → 861 **(+29)** |
| JavaScript playback | 183 → 86 | 128 → 35 | 105 | 311 → 226 **(−85)** |
| Combined | 625 → 501 | 518 → 403 | 183 | 1,143 → 1,087 **(−56)** |

There are two useful answers to “how much?” A demo author would maintain
**239 fewer local lines across the two demos** (20.9%). The maintainer of
the whole set would own the common 183 lines as well, saving **56 lines
overall** (4.9%). The JavaScript slice alone shrank 27.3%. The Haskell
slice grew 3.5%. Its public API, package metadata and dedicated tests would
cost more still. This is one tested cut, with no estimate of a maximum or
of development hours saved.

The two generators shed 27 and 22 local lines respectively. At that
rate a fixed 78-line module would need roughly four similar consumers to
break even on Haskell lines alone. A broader library would change both
sides of that calculation. The better test is whether the next application
can add a useful task without changing the engine.

Counts are physical lines including comments and whitespace. The inputs are
`design/*.hs` plus `mockup/terminal.mjs` and `mockup/preview.mjs` in each
checkout. After extraction we count each application adapter once and the
common generator, driver and engine once. The rehearsal copies the same
driver and engine into both temporary installations. They would need a single
maintained source in a real distribution. The identical 23-line setup scripts,
shell launchers, tests, lockfiles, generated files, experiment patches,
documentation and upstream tools are excluded throughout. Counting Ollama's
1,803 generated YAML lines as hand-written savings would overwhelm the result.

## One keystroke explains the boundary

On the EDGAR list, `q` quits. Inside Find, `q` is text. On the Ollama
recording, `q` always quits. Both terminals read the same physical key.
The meaning belongs to the active task, and the task can change while a
previous event is settling.

```text
Application Haskell
  domain, tasks, typed actions, record projections, examples
                       |
             shared Haskell generator
          /             |               \
  Studio YAML         SCXML           guide.md
  views + slots       behavior        bindings + explanations
          \             /
       app-specific event and view adapters
                       |
      common player + Studio + scxmljs
                       |
       terminal cells and trace observations
```

The current YAML and SCXML alone do **not** close the loop. Each adapter
also says how a decoded key becomes an event, how active state and data
select a view, and how live values replace sample content. This is the
most important missing specification for a third application.

| Behavior | SEC/EDGAR | Ollama |
| --- | --- | --- |
| [Filing model](../../design/Model.hs) and [chat model](https://github.com/black-belt-badger/ollama-brick-demo/blob/b79cfe3b75bf0354bf5d3560d818fb333c39f554/design/Model.hs) | Typed fields, ordered filings, comparison pair, form editor | Route, review, paused fragment, three endings and usage policy |
| Chart structure | Two compound states, six ordinary leaves, shallow history, 34 transition elements including history default | Seventeen ordinary states, 45 transitions, assignments and session counters |
| Screen structure | Eight Studio examples. Recompose them around the current filing, selection and query. | Three layouts per scene, 51 examples. Fill the reply, progress and flags. |
| Escape and text | `escape`, `char` with payload. Bracketed paste only supplies characters in Find. | `esc`, individual events such as `letter_x`. Ignore bracketed paste. |
| Minimum / normal / wide | 40 × 10, 80 × 16, 132 × 15 | 40 × 12, 80 × 16, 132 × 20 |
| Meaning of a successful result | Correct accession, date and document availability | Correct terminal outcome, context eligibility and usage uncertainty |

The [SEC adapter](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/35afd3850c8622cc16a24c4c78931dd46cc77857/mockup/preview.mjs) uses a `player` mapping and
composes pieces. The [Ollama adapter](https://github.com/black-belt-badger/ollama-brick-demo/blob/b79cfe3b75bf0354bf5d3560d818fb333c39f554/mockup/preview.mjs)
uses suffixes, `bindText`, `bindRight` and flags. These conventions are
ours. A Studio canvas alone shows the example values. Avoid encoding a
production filing inventory as one state per row or generating every possible
string a user might type.

### What the rehearsal actually moved

* [Kit.hs](lab/Kit.hs) is a 78-line, `base`-only experiment. It supplies
  `BindingOf key command mode`, key traversal, uniqueness, a generator entry
  point, three outputs, small Studio builders and an XML attribute encoder
  for chart declarations, assignments and transitions. Each application
  retains its own action GADT. The compiler still rejects a command from
  another mode.
* [The common engine](lab/engine.mjs) loads the board, indexes views,
  starts the interpreter, dispatches events, waits for settlement, checks
  viewport fit and formats monochrome or styled lines. The 83-line driver
  comes from [the SEC terminal loop](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/35afd3850c8622cc16a24c4c78931dd46cc77857/mockup/terminal.mjs) with
  [a small adapter change](lab/sec-edgar.patch). It owns raw mode, queued
  keys, bracketed paste boundaries, redraw, resize, signal handling, cursor
  and terminal restoration. The [Ollama changes](lab/ollama.patch) supply
  its own integration. Neither application's test code changed.
* The app still decides what a key means, which pasted text is acceptable,
  how to render its data and how to explain its commands. Both use a
  single active leaf. A resize reprojects a snapshot and cannot advance
  the machine. Playback can run without Haskell or a sibling checkout.

This provides a useful rule for a future change. A new keyboard protocol
or terminal cleanup fix belongs in the player. A new “find by accession”
action belongs in the filing demo. A new usage estimate belongs in the chat
demo. A change to how a transition or field is encoded belongs in the
generator and needs witnesses from both consumers.

## Failure cases that determined the design

The [executable controls](lab/controls.mjs) make deliberately wrong changes
in memory. These are useful acceptance tests for a future Haskell player.

| Experiment | Observation | Consequence |
| --- | --- | --- |
| Type `/8-k`, then Enter in EDGAR | The draft reads `8-k` and the current report wins. | Keep an ordered set of guarded alternatives followed by the fallback. |
| Remove `type="internal"` | The draft becomes `k`. Enter reaches `noMatch`. | Leaving Find runs its exit handler, which clears the query. A flat edge table loses this behavior. |
| Put the unconditional Enter fallback first | The draft stays `8-k` but the result is `noMatch`. | One key can expand to several ordered chart edges. Checking key collisions and checking edge order are different jobs. |
| Send `escape` or `char("x")` at the chat pause | Both inputs leave the recording paused. `esc` stops it and `letter_x` produces EOF. | Make the encoding explicit and test it. A common decoder must preserve application policy. |

The distinction is part of [SCXML transition selection](https://www.w3.org/TR/scxml/#SelectingTransitions),
[internal transitions](https://www.w3.org/TR/scxml/#transition) and
[history](https://www.w3.org/TR/scxml/#history). The selected row must
also survive a failed search, resize and cancellation. The original
[EDGAR traces](../mockups/traces.json) exercise exactly that.

## A small library worth building

The following is a proposal. Only the narrower changes above were tested.

1. **Keep the model ordinary.** Records and sums describe data. A small
   typed binding relates a physical key to a command legal in one mode.
   Reuse GHC record metadata where useful. Let each app specify which fields
   are public, how to format them, what to redact and which actions matter.
   The existing [typed model study](../haskell-ui-model.md) gives the rationale.
2. **Compile one validated description.** Represent identifiers, events,
   ordered transitions, effects, layout elements, style roles, breakpoints,
   typed slots and help entries as data. Use a simple sum for layout elements.
   Use GADTs for mode-specific actions and expressions whose result types
   matter, such as a Boolean guard or a text assignment. Keep constructors
   for trusted markup separate from literal text.
3. **Emit a versioned set of files.** Continue producing Studio YAML,
   SCXML and Markdown. Generate a small binding manifest alongside them
   when a second adapter can consume it. Keep application-specific view
   functions available until the manifest actually covers both cases.
4. **Give the reader one command.** Keep `./play` and `--mono`. Install
   the pinned playback tools once, independently of Stack. A later Haskell
   CLI could run the companion as a subprocess with an explicit argument
   vector and propagate its exit status. That would be a Haskell entry
   point with a Node runtime dependency. Keep the starter executable and
   the eventual Brick application independent.

For example, the tested common type can describe both applications without
forcing one universal action type. These are separate client modules.

```haskell
-- In the shared module
data BindingOf key command mode = Bind key (command mode)

-- In the filing demo
type Binding = BindingOf Key Command

-- In the chat demo
type Binding = BindingOf Key Action
```

A useful next experiment would be a **generated mapping** from a logical
scene to its layout alternatives, slot sources and key encodings. For
example, `DaemonPause` at 132 × 20 chooses `DaemonPauseWide`, takes the
reply from the chart's `reply` field, and reads `progress` for the status
bar. The same projection must survive shrinking to `DaemonPauseCompact`.
EDGAR additionally needs indexed lookup by selected filing, list selection
and composition of the editor. A grammar that needs an embedded programming
language to do the latter is a reason to keep the explicit adapter.

### Validation belongs before rendering

| Reject during generation | Check again at the boundary |
| --- | --- |
| Duplicate IDs, unknown initial state, missing target, dangling projection or unreadable slot | Compile the real document, start the actual chart and reach each advertised screen. |
| Ambiguous physical keys in one mode, misplaced fallback or unsupported chart construct | Inject every binding and ignored key. Verify focus, data, outcome, help and stopping behavior. |
| Missing narrow layout, ambiguous size ordering or mismatched slot type | Inspect styled and plain cells at each breakpoint and one cell below. Resize without transitions. |
| Arbitrary effect code in portable examples | Keep a closed expression vocabulary. Include a negative fixture for each unsupported feature. |

Start with the intersection of real needs, including the hierarchy required
by EDGAR. Support one active leaf, compound states, initial children, shallow
history, entry and exit, guarded transitions in order, assignments, final
states, booleans, integers, text and the limited text operations the fixtures
use. Defer parallel regions, arbitrary scripts, external invocation, timers,
HTTP and persistent effects. Define errors for unsupported constructs.
The current charts use the [ECMAScript data model](https://www.w3.org/TR/scxml/#ecma-profile).
The proof still accepts trusted expression strings and Studio markup.
It is unsuitable for unreviewed inputs.

YAML quoting, [XML attribute escaping](https://www.w3.org/TR/xml/#AVNormalize),
ECMAScript literals, Studio markup, Markdown and terminal control characters
have independent rules. The experiment escapes selected boundaries on known
fixtures. For a public interface, test apostrophes, ampersands, quotes,
brackets, multiline values, combining characters, wide glyphs and control
text. Prefer structural emitters where the [YAML](https://yaml.org/spec/1.2.2/)
or XML vocabulary expands. Compare parsed meaning and visible cells if a
serializer changes whitespace or anchors intentionally.

## Can playback itself be Haskell?

| Path | Evidence and tradeoff | Recommendation |
| --- | --- | --- |
| Haskell generator plus a pinned Node companion | [Studio's exported API](https://github.com/marcus/tui-studio/blob/001147d099c9cede141bc9468d344c679a4ffe71/README.md#using-the-engine-as-a-library) produces styled cells, ANSI and SVG. [scxmljs](https://scxmljs.tinyactors.dev/) already executes the charts. [Node's TTY API](https://nodejs.org/docs/latest-v24.x/api/tty.html) covers raw mode and resize. | Proven path for these fixtures. Keep it as the reference when implementing another backend. |
| Haskell authoring with general serialization packages | [yaml](https://hackage.haskell.org/package/yaml) and [xml-conduit](https://hackage.haskell.org/package/xml-conduit) supply parsing and writing. Layout policy, event ordering, expressions, typed references and tests remain our work. | Keep the trial small. Evaluate the extra dependencies when structured output warrants them. |
| Existing Haskell SCXML tool | [scxml-statecharts 0.3.0.0](https://hackage-content.haskell.org/package/scxml-statecharts-0.3.0.0/src/README.md) compiles an embedded chart to Haskell types. Its documented subset excludes guards, history, multiple transitions for one event and our assignment vocabulary. | Valuable example of type generation. Neither current chart fits unchanged. This is a bounded comparison, not a claim about every package. |
| Native Haskell interpreter and renderer | [vty-crossplatform](https://hackage.haskell.org/package/vty-crossplatform) can supply terminal backends. We would still need chart semantics, width handling, styles, layout and a new test matrix. | If offline distribution without Node becomes a requirement, interpret the same restricted Haskell description directly. Retain SCXML and Studio as independent references. |
| A later Brick application | [The Brick assessment](../brick-and-the-mockup.md) maps typed actions and projections to real widgets. | Reuse bindings, help, state transitions and witnesses where they describe real behavior. Leave synthetic response choices and finite example data behind. |

## Reproduce the measurement

The [rehearsal](lab/rehearse.sh) exports two exact Git trees to a temporary
directory. It needs both commits locally. This extra requirement applies
only to the cross-project experiment. Neither normal demo depends on the
other. Use Git, Bash, GNU patch, tar and GHC with `runghc`. The optional
player pass also needs tmux and the SEC checkout's existing pinned tools.

From this repository, with the Ollama checkout beside it, run

```sh
bash docs/shared-mockups/lab/rehearse.sh . ../ollama-brick-demo
# Optional playback evidence, after bash mockup/setup.sh in this checkout
bash docs/shared-mockups/lab/rehearse.sh . ../ollama-brick-demo --player
```

The script applies the two pinned patches only to the exported trees. It
compares both original and extracted generators with the checked-in files,
then feeds the extracted artifacts to the players. The common driver and
engine are copied from one source each. In the two wrong-mode checks GHC
must report the two expected types. No model, account, filing service,
application database or external checkout is mutated.

**Observed on Linux** with GHC 9.10.3, Node 24.22.3, tmux 3.5a,
[Studio 001147d](https://github.com/marcus/tui-studio/tree/001147d099c9cede141bc9468d344c679a4ffe71)
and [scxmljs 0.6.0](https://www.npmjs.com/package/@tinyactors/scxmljs/v/0.6.0).

* All six outputs matched byte for byte. GHC rejected Browse in Find and
  Finished in Reviewing.
* 28 Node tests passed across the handwritten SEC board (8), generated
  SEC board (9) and generated Ollama replay (11).
* Six terminal runs passed covering default, generated and generated
  monochrome invocations in each demo. Ollama's default already uses the
  generated variant. These are six runs, with some repeated coverage.
* The negative controls reproduced query loss, the misplaced fallback and
  the two input encoding failures. None of this establishes arbitrary
  SCXML compatibility, Windows support, or field usability.

## Decision for the next demo

When a third workflow is scheduled, first share the driver and session
adapter with pinned consumer tests. Then make the Haskell generator accept
a small typed task description and emit the three existing outputs. Try the
manifest on Ollama and use EDGAR's editor as the harder counterexample.
Require existing traces, generated help, size boundaries and terminal
restoration to survive. Ask a new reader to add a binding in one place and
run the example without editing the shared engine.

**Defer a public package** until a third workflow can do that without
adding application-specific cases to the library. Track local code,
installation burden and time to the first working screen separately.
The original players stay intact while this decision is reviewed.
