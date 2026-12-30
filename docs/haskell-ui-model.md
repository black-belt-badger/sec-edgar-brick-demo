# How much interface can we derive from Haskell?

**Follow-up.** [The proposed library](filing-library.md#fit-with-the-typed-ui-proposal)
adds a distinction between local questions, durable changes and explicitly
approved network work to the interaction model.

**Decision and working experiment · 30 December 2026 · [Issue #6](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/6)**

**Use the program as the authority once a design is adopted.** Keep an
ordinary domain model. Add a small, inspectable Haskell description of
the tasks a person can perform on it. Interpret that description for a
mockup, the application and reference documentation. Start with ordinary
records and sums. Introduce a GADT where it prevents a concrete mistake.

The earlier [typed views proposal](typed-views.md) started from widgets.
I would now start one level earlier, with the **task**. A reader wants to
identify the original annual report and quote its accession. A table,
card or graph is a way to do that. The question and what constitutes a
correct answer should survive a different screen design.

## Try the result

From the repository root, after [one-time setup](../README.md#play-the-mockup),

```sh
./play --generated
./play --generated --mono
./play --generated --help
```

On the last row, type `/10-k` and press Enter. The selection moves to
the **first** 10-K, ending in `000017`. Open Find again, enter `q`,
press Enter, resize, then press Esc. The draft disappears and the same
filing remains selected. Compare with plain `./play`, the earlier
hand-authored design. Both bundles run offline through the
[shared player](binding-manifest.md). No EDGAR application code in Brick has been written.

![The generated Find view preserves the 2025 10-K while marking the unsuccessful query.](generated/no-match.png)

[The generated guide](generated/guide.md) is also the help for this variant.
[The color study](color-in-the-terminal.md) explains the palette and the
monochrome test.

## What was actually generated?

| Authoritative input | What consumes it | What you can inspect |
| --- | --- | --- |
| [Domain.hs](../design/Domain.hs) | Plain record, sum types, accession newtype and derived `Generic` metadata | No UI methods on the domain types |
| [Model.hs](../design/Model.hs) | Ordered example records, typed columns, labels, comparison pair, mode-specific bindings and color roles | The compact declaration to edit |
| [Studio.hs](../design/Studio.hs) | Layout rules for this task, with field projections and key hints | [Studio YAML](generated/filings.tui.yaml) with eight examples and player templates |
| [Interaction.hs](../design/Interaction.hs) | Command meanings, chart translation, first matches, explanations and examples | [SCXML](generated/filings.scxml) and [Markdown guide](generated/guide.md) |
| [Bindings.hs](../design/Bindings.hs) and [Manifest.hs](https://github.com/black-belt-badger/tui-mockup-kit/blob/1c19135e98397b96183c9980aaa2c3d830add3e8/src/TUI/Mockup/Manifest.hs) | Physical keys, paste, view priority and slot mappings | [Binding manifest](generated/bindings.json) |
| [Generate.hs](../design/Generate.hs) | Schema coverage and fixture validation, then the four writers | Reproducible files that can be reviewed and played without GHC |

Here is the useful distinction. A **single source of truth** means each
decision has one owner. It does not imply one enormous record. The model
owns the binding of slash to Begin. The chart compiler knows how Begin
changes state. The layout interpreter knows where to show the key. The
author writes the explanation of Begin once. Neither the XML nor the guide
is edited to rebind it.

The original `docs/mockups` directory remains an independent control.
The generator reads **none** of those illustrations or transitions. It
also never reads the expected traces. The shared player decodes terminal keys,
applies the manifest's paste and layout rules, fills slots and restores
the terminal. The YAML `player` map holds reusable fragments.
The standard Studio board by itself does not execute SCXML.

### Three experiments that changed the recommendation

1. **One edit, four results.** In a temporary copy, rebind Begin from
   `/` to `?`. The hints, manifest and guide change. In the actual SCXML
   interpreter `/` no longer opens Find, `?` does, and `/` still types a
   slash inside the field. This tests coupling across interpreters.
2. **Compile-time rejection.** Put `Quit` into the Find bindings.
   GHC rejects it. `Command Browse` and `Command Find` are distinct.
   A mode-indexed GADT earns its place here. It does not prove that the
   Quit implementation, the hint or the rest of the chart is correct.
3. **Schema drift.** Add `internalNotes :: String` and give each example
   a value. The generic inventory detects the unreviewed selector and
   generation stops. A new field should never become public just because
   an engineer added it to a record. In a larger design add an explicit
   `Hidden reason` policy for intentionally excluded fields.

[The repeatable check](../design/check.sh) performs all three experiments.
The [original JSON traces](mockups/traces.json) have a different job.
They reject a change in agreed behavior even if every generated artifact
agrees with that change. Changing the contract requires separately reviewing
the examples with a person who understands the task.

## Why the filing schema has its own module

A filing has an accession and a reporting date even when nobody is browsing it. `Domain.hs` expresses those facts with ordinary Haskell types. `Accession` wraps the identifier, `Form` distinguishes annual, amended and current filings, and `ReportingDate` distinguishes a period end from an event date. The `Filing` record combines them with the filed date and an optional primary document path. Its only import is `GHC.Generics`. [Domain declarations](../design/Domain.hs)

The split gives a schema change a visible review point. `Model.hs` supplies the example filings, the comparison pair and the typed fields in `summary` and `document`. `Generate.hs` reads the five selector names from the derived `Generic` representation of `Filing` and checks them against that authored list. Adding a fixture value for a new `internalNotes` field still stops generation until its display policy is reviewed. Keep the record, field inventory check and filing-specific display decisions in this demo, with those responsibilities in their respective modules. [Model](../design/Model.hs) · [Generator](../design/Generate.hs) · [Schema-change test](../design/check.sh)

Ollama’s `Route`, `Ending` and `Usage` also describe data, but its generator has no corresponding field inventory. The recording uses a route to choose the next page, an ending to decide which reply evidence survives, and fixed token counts to illustrate cost. Keeping these declarations in the replay model serves the current walkthrough. The kit can generate and play both designs using keys, scenes and artifacts without importing either domain. [Replay model](https://github.com/black-belt-badger/ollama-brick-demo/blob/43a3c7be9c2e2f300a984a736ed1cfdad2a4e752/design/Model.hs)

## What Haskell knows without a UI interface

Most business records and alternatives are products and sums. That gives
us a useful structural starting point. Arbitrary Haskell values can also
be functions, opaque resources, recursive or infinite structures, indexed
values and existentials. Even a finite record can contain an unbounded
list. Neither compiler internals nor `Show` constitute a presentation
contract. A public accessor is often the best description available.

| Technique | Useful automation | Boundary and recommendation |
| --- | --- | --- |
| [GHC.Generics](https://hackage-content.haskell.org/package/base-4.20.2.0/docs/GHC-Generics.html) and [stock deriving](https://downloads.haskell.org/ghc/9.10.3/docs/users_guide/exts/generics.html) | Walk the sum of constructors and product of fields, retaining available metadata. Suggest headings, scaffold record sections or enumerate a finite nullary choice. | Requires an instance. Positional fields can have no selector. Our small `Labels` traversal supports a single named product and inspects no field values. It cannot infer units, sensitivity, sort policy or interaction. |
| [HasField](https://downloads.haskell.org/ghc/9.10.3/docs/users_guide/exts/hasfield.html) and [generic-optics](https://hackage-content.haskell.org/package/generic-optics) | Typed projections and reusable nested access. With suitable in-scope selectors, `getField` needs no UI class or `Generic`. | The prototype’s `Field` packages a selector and its matching formatter. A typo or an accession formatter used for a date fails to typecheck. Some existential or higher-rank fields cannot be solved automatically. |
| [Standalone deriving](https://downloads.haskell.org/ghc/9.10.3/docs/users_guide/exts/standalone_deriving.html) and [DerivingVia](https://downloads.haskell.org/ghc/9.10.3/docs/users_guide/exts/deriving_via.html) | Introduce a representation or reuse a policy via a suitable wrapper. A local newtype can separate two presentation policies. | Standalone stock derivation normally needs constructors in scope. Avoid orphan instances for foreign types. A wrapper cannot recover hidden information. |
| [generics-sop](https://github.com/well-typed/generics-sop) | A uniform list of constructor products and datatype metadata makes generic tables of handlers attractive. | Consider if the generic traversal becomes substantial. The extra machinery does not resolve business semantics. |
| [Data.Data](https://hackage-content.haskell.org/package/base-4.20.2.0/docs/Data-Data.html) and [Type.Reflection](https://hackage-content.haskell.org/package/base-4.20.2.0/docs/Type-Reflection.html) | Traverse values with a `Data` instance or recognize types at runtime. Useful for developer inspectors. | Type identity alone cannot enumerate an arbitrary record’s fields. Limit recursion, avoid forcing large values and never publish an unrestricted inspector as a finance screen. |
| [Higher-kinded records with barbies](https://hackage-content.haskell.org/package/barbies) | Use one field structure with different wrappers for labels, drafts, validation or final values. | Particularly useful for forms we own. Changing existing business records to parameterize every field is intrusive. Try a separate form model first. |
| [Template Haskell](https://downloads.haskell.org/ghc/9.10.3/docs/users_guide/exts/template_haskell.html) | Inspect declarations and emit a typed scaffold or specialized code at build time. | Staging, build complexity and generated diagnostics have a cost. Reification does not grant permission to disclose a field. Avoid until repeated boilerplate justifies it. |

**Non-intrusive has several meanings.** A type we own can derive `Generic`
without learning about the UI. A record with public fields can supply
`HasField` evidence without any edit. For a third-party abstract type use
ordinary exported functions. A production field description can store a
getter `r -> a` and a formatter `a -> DisplayValue`, with the type `a` hidden
by the constructor. An adapter may build a small local read model when
several inputs must be combined.

### A real counterexample from this workspace

The [public SEC.Edgar module at 22af730](https://github.com/black-belt-badger/sec-edgar-api/blob/22af7308978310b0f503f0007903ff2f02afed31/src/SEC/Edgar.hs#L8-L36)
deliberately exports `Filing` abstractly. Its accessors are ordinary
functions to protect validation. The [existing demo](https://github.com/black-belt-badger/sec-edgar-demo/blob/01dcd88731c395af4e5f7413df910510157476b4/src/Demo/Filings.hs#L22-L31)
already uses them. These were read-only source comparisons.

| What the prototype wants | What this public API supplies | Integration decision |
| --- | --- | --- |
| Form and accession | Both return `Text` | Project through `form` and `accession`. Preserve punctuation and the amendment suffix. Use distinct local types where mixing them would matter. |
| Filed date | `filedOn` returns a `Day` | Format explicitly. Never substitute it for the period end. |
| Primary filename | `documentUrl` returns `Maybe Text` | Show a URL or define a separate validated filename projection. Preserve absence. |
| Report date and “same period” pair | No corresponding accessor on this `Filing` | Omit the comparison until another validated source supplies that evidence. |
| Company CIK | Separate opaque `Cik` and `renderCik` | Carry issuer context separately. Do not derive it from the accession prefix. |

The synthetic `Filing` in this experiment is intentionally richer in one
respect and narrower in another. It contains a reporting date and only
three possible forms. A real adapter must retain unfamiliar form codes.
No changes to the SEC API or its consumers are required to explore this.

## The missing piece is an inspectable interaction model

Consider a reducer `step :: State -> Event -> State`. We can execute it.
In general we cannot extract a complete, finite, human-readable chart,
find all legal inputs or synthesize good instructions by examining an
arbitrary function. The same applies to a `State -> Widget` function.
A finite vocabulary of **named decisions** is what makes several useful
interpretations possible.

| Knowledge | Author once | Derive or check |
| --- | --- | --- |
| Domain and access | Public projections, identity, units, labels, provenance, omission rules | Columns, controls, inspectors, schema coverage |
| Task and navigation | Modes, commands, input ownership, preconditions, outcomes, recovery, side effects | Active shortcuts, help, finite chart, reachability examples, application dispatch |
| Presentation | Role, grouping, priority, minimum information, comparison evidence and layout choices | Studio cases, terminal widgets, GUI components, monochrome fallback |
| User guidance | Goal, reason, examples, terminology and consequences | Mode reference, walkthroughs, key tables, screenshots and links into a maintained manual |

There are good Haskell precedents. [Servant’s documentation interpreter](https://docs.servant.dev/en/0.20.3.0/tutorial/Docs.html)
derives API structure while examples and parameter meaning need additional
evidence. [optparse-applicative](https://github.com/pcapriotti/optparse-applicative)
uses the parser description for usage and help. [Free Applicative Functors](https://arxiv.org/abs/1403.0749)
explains why fixed structure can be inspected before execution. This is
useful for a group of independent fields. When the result of one command
determines the next screen, represent the alternatives explicitly or
acknowledge that only the executed path is known. The state-machine
testing tradition exemplified by [quickcheck-state-machine](https://hackage-content.haskell.org/package/quickcheck-state-machine)
is a reason to keep a separate oracle for important behaviors.

**What I would build next.** Keep `Command mode`. Add a small typed
transition vocabulary only for shared behaviors such as first exact
match, set selection, keep draft, show failure and return. Give it a pure
Haskell interpreter and an SCXML interpreter. Let application-specific
effects return named outcomes such as `Loaded` or `Unavailable`. Avoid
embedding arbitrary Haskell predicates in a chart exporter. Where a rule
cannot be translated, document the boundary and test examples through
both sides. SCXML defines [statechart semantics](https://www.w3.org/TR/scxml/),
not the meaning of an EDGAR filing.

**Current limit.** The spike translates command constructors directly to
SCXML. It has no second Haskell reducer. It specializes movement and
first-match guards to four fixture rows. Layout templates, explanatory
prose and command implementation are authored Haskell. A GADT does not
magically derive them. This is useful evidence for a small shared model,
not evidence that a universal UI generator will pay for itself.

## When should generation happen?

* **Refinement.** Freely sketch in YAML, Salt or a diagram. Review actual
  examples and keyboard costs. Once adopted, encode the agreed choices
  in Haskell and mark earlier sketches as historical controls. Avoid
  round-trip editing and silent overwriting of someone’s design.
* **Build and review.** Typecheck the description. Generate finite examples,
  the chart, guide and optionally a diagram from the chart. Version the
  human-reviewable outputs and fail on regeneration drift. The experiment
  uses a normal executable script via `runghc`, independent of compiling
  the starter. No compiler plugin or splice is required.
* **Run time.** The eventual Brick application should interpret the typed
  model directly. Derive a plan from validated data, available cells,
  task, previous plan and user preference. See [the adaptation policy](typed-views.md#a-deterministic-choice-when-the-answer-arrives).
  Use one browse mode with a selected accession for live data. Creating
  a state per row is strictly a fixture technique. Keep application
  execution independent of Node, rendered screenshots and SCXML.
* **Manual release.** Generate reference tables and task paths from the
  same version as the binary. Capture examples from the running backend
  once it exists. Run each published key sequence against the built app.
  Keep human-authored context, risk explanations and troubleshooting in
  reviewed prose. Mark unavailable features explicitly. A screen example
  is evidence of one path, never a proof that a task is understandable.

## Reproduce the experiment

Use the repository toolchain and [player setup](../README.md#play-the-mockup).
Only the generator uses GHC. It uses `base` and the pinned `tui-mockup-kit` library. The tests also need
the installed player dependencies and tmux for terminal checks.

```sh
make build  # intentional refresh
bash design/check.sh                                           # compare in a temporary directory
npm --prefix mockup test
bash mockup/terminal-test.sh --generated
bash mockup/terminal-test.sh --generated --mono
```

Regeneration produces four text files. The illustration is a separate
review snapshot. To refresh it with TUI Studio and the Linux rasterizer,

```sh
lab=$(mktemp -d)
mockup/.studio/bin/tui.js screenshot docs/generated/filings.tui.yaml --state noMatch -o "$lab/failed.svg"
gdk-pixbuf-thumbnailer -s 1360 "$lab/failed.svg" docs/generated/no-match.png
```

The test suite replays the original six traces at three sizes for both
variants. The small generator assumes trusted ASCII fixtures, a known
set of forms, one reviewed pair and bounded content. It formats YAML and
XML for this vocabulary only. Use structured serializers, escaping for
embedded expressions and markup, and measured text widths before taking
arbitrary data. The prototype tests no live service, trading workflow,
production authorization, screen reader or real user performance.
