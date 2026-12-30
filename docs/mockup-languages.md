# Specifying what a terminal shows and what its keys do

**Research note · 30 December 2026 · [Issue #4](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/4)**

**Follow-up.** [Play the two specifications together](../README.md#play-the-mockup)
or see [how they map to Brick](brick-and-the-mockup.md). The comparisons
below describe the original separate trials.

**Start with [the working examples](mockups/README.md).** They describe
one filing lookup in four existing notations. You can inspect the pictures,
change the source, render the same selection at three widths and replay
keyboard decisions without implementing the application.

For this demo I would use **TUI Studio YAML for screens** and **W3C SCXML
for input that depends on state**. A small set of examples in JSON checks
the behavior. For the original four-row, arrows-only walkthrough, the YAML
and a short key table would be enough. Add the executable chart when the same
key can do two things, as it can in the experimental Find field.

![A 132-column mockup with the original annual report selected and its amendment visible in the read-only pane.](mockups/wide.png)

On a large monitor the reader gains a comparison without acquiring another place to move the cursor.
The extra columns answer *“Is there a later filing for this period?”* The
sample still cannot answer *“What did the amendment change?”*

## What counts as a specification?

Consider one interaction. A reader highlights the annual filing, starts a
form lookup, types `q`, gets no match and cancels. A reviewer needs to
answer five different questions.

| Question | Useful artifact | A mistake it can expose |
| --- | --- | --- |
| What is the person trying to finish? | [Task with an answer key](filing-field-test.md) | Selecting the newer amendment when the request names the original |
| What is visible together? | [A grid with actual data](mockups/filings.tui.yaml) | A clipped accession, swapped date labels or a missing exit hint |
| Which element receives input? | [Focus and key declarations](mockups/mono/find.yaml) | A list that still accepts movement behind the field |
| What changes and what survives cancellation? | [An executable statechart](mockups/filings.scxml) | A global quit action consuming `q` or a lost selection |
| How can another tool challenge the design? | [Input and expected results](mockups/traces.json) | A plausible diagram with a different outcome after Backspace or Esc |

A PNG answers the first visual review. A structured file lets a tool inspect
individual parts. An executable model can take a transition. A trace can
disagree with the model. Those are different kinds of evidence. A file being
XML or YAML says very little about which kind it contains.

### Why test this early?

Houde and Hill’s [What Do Prototypes Prototype?](https://hci.stanford.edu/courses/cs294h/2006/readings/houde-prototypes-97.pdf)
distinguishes the job an artifact does in someone’s life, how it looks and
feels, and how it works internally. Pick the uncertainty before choosing the
tool. A spreadsheet comparison can test whether a filing browser earns its
place. A terminal grid can test whether both identifiers fit. Neither resolves
how Esc behaves over a particular remote connection.

[Walker, Takayama and Landay](https://journals.sagepub.com/doi/10.1177/154193120204600513)
found similar performance at uncovering usability issues across low- and
high-fidelity web prototypes in their experiment. That is a reason to try
cheap sketches for wording and workflow. Their study did not evaluate
terminal timing, financial accuracy or long-term adoption. Use the
[field test](filing-field-test.md) for those questions about actual work.

## Four approaches tried on the same case

The comparison uses identical synthetic filing identities and one deliberate
input mistake. All four tools below ran locally. The remaining alternatives
are assessments of published specifications and documentation.

| Candidate | What the machine can inspect | What happened in this trial | When I would use it |
| --- | --- | --- | --- |
| [PlantUML Salt](https://plantuml.com/salt) | Widget-like text, groups, rows and columns | [The source](mockups/filings.salt) rendered the failed query in a compact sketch. The font and drawing determine the width. Labels for Enter and Esc are inert. | An inexpensive review of wording or grouping shared by GUI and TUI developers |
| [Mono Designer](https://github.com/coreyt/monospace-design-tui/blob/866322e8a4d799686b76f390cfb28ce80c6c3bef/dev/designer/dsl-spec.md) | Named regions, component roles, actions, focus order, transitions and scoped footer keys | [The YAML](mockups/mono/find.yaml) caught a focus disagreement. Its text projection showed component purposes but omitted the literal row values. | Review who owns input and which commands are discoverable before deciding geometry |
| [Marcus Vorwaller’s TUI Studio](https://github.com/marcus/tui-studio/tree/001147d099c9cede141bc9468d344c679a4ffe71) | Cell dimensions, layout tree, actual rows, selection, cursor, styled cells and bounds | [Eight views](mockups/filings.tui.yaml) compiled. Overriding one viewport silently damaged the header. The dedicated compact composition kept both IDs. | Primary visual source for this terminal. Inspect the cells as well as the preview. |
| [SCXML 1.0](https://www.w3.org/TR/scxml/) with [scxmljs](https://scxmljs.tinyactors.dev/docs/getting-started/) | Active states, events, conditions, history and data updates | [Six traces](mockups/traces.json) passed 54 steps. Changing the quit guard in a disposable copy made the replay fail. The chart has no geometry. | Input behavior that is costly to infer from a stack of pictures |

The names can be confusing. [ipedrazas/tui-studio](https://github.com/ipedrazas/tui-studio)
is a different visual editor with a `.tui` JSON format and code export.
The examples here use **marcus/tui-studio** and its `.tui.yaml` format.
No interchange or Brick code generation was assumed.

### The two failures worth keeping as examples

**A valid grid can be wrong.** The 80-column layout put the company ID on
the left and the sample label on the right. At 40 columns both were drawn,
one over the other. See the [reproduction](mockups/README.md#read-the-screen).
Require evidence for full values in the *rendered* result. Searching the
source for the identifier would have passed either layout.

**A visible list need not own input.** Mono Designer warned with `H002` when
a `list` was omitted from the field’s focus order. Adding it to the focus
order would change the proposed interaction. While typing, the previous
selection is only context. Describing it as a `summary` in that view retained
the intended behavior and cleared the warning. The
[projector at the tested revision](https://github.com/coreyt/monospace-design-tui/blob/866322e8a4d799686b76f390cfb28ce80c6c3bef/mono-designer/mono_designer/projectors/ascii_screen.py)
also explains why it cannot settle whether a 20-character accession fits.

The tools overlap. Maintaining all four versions of every screen would soon
produce disagreements. Keep the Salt and Mono samples here for comparison.
For a real iteration, edit one visual source and one behavioral source at most.

## How the established languages fit

### From finance terminals to model-based interfaces

Some of the most relevant precedents predate graphical prototyping tools.

- **[IBM ISPF panel definitions](https://www.ibm.com/docs/en/zos/3.2.0?topic=guide-introduction-panel-definition-sections).**
  The body names variable fields. Other sections initialize a panel, process
  input and prepare it for redisplay. The useful design question is what
  happens on the *second* display. After a failed lookup, keep the query,
  explain the problem and put the cursor where the person can recover.
- **[CICS Basic Mapping Support](https://www.ibm.com/docs/en/cics-ts/6.x?topic=support-receiving-mapped-data).**
  A map connects terminal fields and named data in the application. Borrow
  the discipline of distinguishing output-only values from editable input.
  A visible CIK is not an invitation to change the company. These are
  platform-specific precedents. Neither is required here.
- **[W3C model-based UI work](https://www.w3.org/TR/mbui-intro/).**
  The [task model](https://www.w3.org/TR/task-models/) can describe ordering
  and alternatives. The [abstract UI model](https://www.w3.org/TR/abstract-ui/)
  describes interaction independently of the platform and defines an XML
  representation. These are Working Group Notes. The useful separation here
  is between selecting a filing, presenting a selection control and choosing
  a particular widget or cell layout.
- **[UIML 4.0 committee draft](https://docs.oasis-open.org/uiml/v4.0/cd01/uiml-4.0-cd01.pdf).**
  Separates parts, content, style and behavior rules. It is an instructive
  design if a single source must address multiple widget sets. A renderer
  and a mapping to terminal controls would still have to be chosen.
- **[OMG Interaction Flow Modeling Language](https://www.omg.org/spec/IFML/About-IFML).**
  IFML is the closest formal answer to “UML for the user interface”.
  Its [view containers, components, events and flows](https://www.ifml.org/ifml-primer/)
  can express a selection supplying data to a detail component. OMG publishes
  the metamodel, profile and diagram interchange files in XMI. That pays off
  when several applications share navigation and data flows. It does not
  specify what survives in 40 columns.

For example, the same logical selection could feed a spreadsheet row, a
web detail panel or a terminal preview. The neutral requirement is that the
accession used to populate detail must be the one selected. A particular
terminal representation can satisfy that requirement at 132 columns and
still fail at 40.

### Pictures, statecharts and executable behavior

[Harel’s statecharts](https://www.sciencedirect.com/science/article/pii/0167642387900359)
extend conventional state machines with hierarchy, concurrency and
communication. Hierarchy alone earns its place here. All four browse states
share an exit policy. Both editing states share cancellation. The previous
row can be remembered once.

| Choice | What it buys | What remains to decide |
| --- | --- | --- |
| [UML 2.5.1](https://www.omg.org/spec/UML/) and XMI | A formal modeling vocabulary and machine-readable metamodels | Which editor, interchange profile and execution semantics the team will require |
| [PlantUML state diagrams](https://plantuml.com/en/state-diagram) or [Mermaid](https://mermaid.js.org/syntax/stateDiagram.html) | Reviewable text diagrams. The [sample diagram](mockups/README.md#follow-the-input) sits beside the key table. | A labelled arrow alone cannot test the Esc key. Keep diagrams small and derived from the agreed behavior. |
| [W3C SCXML](https://www.w3.org/TR/scxml/) | Defined execution rules, compound states, guards and shallow history. [Qt Creator](https://doc.qt.io/qtcreator/creator-scxml.html) offers a graphical editor. [scxmljs](https://github.com/tinyactors-dev/scxmljs) offers a running chart view and a headless interpreter. | Pin the interpreter and data model. Test interoperability before switching. Our example uses ECMAScript conditions and assignments. |
| [XState and Stately](https://stately.ai/docs/model-based-testing) | Interactive simulation and generation of paths from a machine for model-based tests | Attractive for teams already using JavaScript or TypeScript. Decide who maintains the machine if the application is Haskell. |
| [Quint](https://quint.sh/docs/checking-properties) | Check properties across behaviors, for example whether a refresh could replace the selected filing during cancellation | Useful when asynchronous events make examples inadequate. A [simulation](https://quint.sh/docs/simulator) samples executions. It cannot certify a screen layout. |

Do not turn every record, screen width and possible query into a separate
state. The sample names four rows to keep the graph inspectable. A product
would normally carry the selected accession and query as data. The interaction
states are browse, edit and recover from a miss. Width changes the presentation.
Only promote it to a behavioral state if it changes available actions.

### When a graphical tool is the better experiment

| Need | Candidate and useful capability | Limitation for this experiment |
| --- | --- | --- |
| Let colleagues try a branched flow | [Figma prototype triggers](https://help.figma.com/hc/en-us/articles/360040035834-Prototype-triggers) include keyboard shortcuts. [WireframeSketcher](https://wireframesketcher.com/features.html) stores XML and supports linked screens and clickable exports. | A keyboard trigger can advance a frame without exercising typing, editing or terminal decoding. |
| Draw a form in a designer and keep its structure in Git | [Qt Widgets Designer](https://doc.qt.io/qt-6/designer-using-a-ui-file.html) stores a UI description in XML. [GtkBuilder](https://docs.gtk.org/gtk3/class.Builder) constructs objects from XML. | These formats target their widget systems. A terminal still needs a layout and input policy. |
| Try real focus handling in a GUI prototype | [Qt Quick Keys](https://doc.qt.io/qt-6/qml-qtquick-keys.html) can route key events. [Slint FocusScope](https://docs.slint.dev/latest/docs/slint/reference/keyboard-input/focusscope/) can receive keyboard input and shortcuts. | Both move closer to implementing a second UI. Use them if the target is also graphical. |
| Describe many similar data-entry forms | [JSON Forms UI schema](https://jsonforms.io/docs/uischema/) and [rules](https://jsonforms.io/docs/uischema/rules/) express layouts, controls and conditional visibility or enablement. | Strong for fields and validation. Search history and application-wide shortcut precedence still need a policy. |
| Test a running TUI | [Textual’s Pilot](https://textual.textualize.io/guide/testing/) can drive a Textual app. [VHS tapes](https://github.com/charmbracelet/vhs) script terminal actions. [asciicast v3](https://docs.asciinema.org/manual/asciicast/v3/) records timed events. | Valuable later. A recording captures a path and cannot tell us what an untried key should do. Building a second TUI solely to test Brick would duplicate work. |
| Review business cases in plain language | [Gherkin scenarios](https://cucumber.io/docs/gherkin/reference/) express preconditions, actions and expected results. | Execution needs [step definitions](https://cucumber.io/docs/cucumber/step-definitions/). For six short key sequences, the JSON examples are easier to inspect character by character. |

## A review procedure that carries over to another tool

1. **Name the result.** Write a question and its correct answer before
   drawing anything. Include a plausible wrong answer. Here the two filings
   share a period but have different accessions.
2. **Specify what is read.** Mark identity, source, variable fields and
   missing values. Use actual-length examples. Draw the widest useful
   comparison first, then decide which information must remain when space
   disappears. Never remove the only way to distinguish the two answers.
3. **Specify what is written.** For each focus owner list text input,
   movement, submission, cancellation and unsupported keys. Write down what
   a failed submission retains and where focus returns. Treat paste as
   data. A pasted `q` must not become a quit command.
4. **Try the same input in different states.** Test `q` and `/` in both the
   list and the field. Try an empty field, an invalid value, a correction,
   an interrupted lookup and a second cancellation from a different row.
   Check the resulting value as well as the state name.
5. **Keep the remaining uncertainties visible.** A logical event arrives
   after the terminal has interpreted bytes. Some legacy terminals cannot
   distinguish Ctrl+I from Tab, or an isolated Esc immediately from the
   beginning of a sequence. See the [kitty keyboard protocol rationale](https://sw.kovidgoyal.net/kitty/keyboard-protocol/).
   A GUI also distinguishes key events from [composition and input](https://www.w3.org/TR/uievents/).
   [Unicode’s width guidance](https://www.unicode.org/reports/tr11/) cautions
   against using East Asian Width alone for terminals. Test the actual
   terminal, keyboard layout, multiplexer and assistive technology later.
6. **Hand off the examples.** If the [walkthrough](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/2)
   is scheduled, translate the agreed input cases into tests of the
   [Brick event handler](https://github.com/jtdaugherty/brick/blob/2.9/docs/guide.rst).
   Compare the full selected ID, labels, focus and exit behavior in a
   pseudo-terminal. There is no need to ship a second state machine, a
   YAML renderer or a JavaScript runtime with the executable.

**Decision for the next design session.** Put the wide comparison next to
the ordinary list. Ask someone to identify the original and the amendment,
then hand over the correct reference. Remove the comparison if it increases
wrong selections. Leave Find out of the first walkthrough unless longer lists
demonstrate a need. Its value here is that it makes input mistakes testable
before any Brick work begins.
