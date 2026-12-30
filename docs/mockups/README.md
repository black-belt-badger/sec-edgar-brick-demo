# A filing lookup before writing the application

**Design experiment · 30 December 2026** · [Research and alternatives](../mockup-languages.md) · [Synthetic case and answer key](../filing-field-test.md)

**[Play this lookup in your terminal](../../README.md#play-the-mockup).**
The [follow-up experiment](../brick-and-the-mockup.md) connects these
screens and the chart, including the resize and keyboard tests.

Try to answer two questions. Which annual report was originally filed for
September 2025? If I press `q` now, will it type or quit?

The first question tests what is visible. The second tests who receives
input. These examples use the same four synthetic filings throughout.
The [starter](../../app/Main.hs) remains unchanged. The search field is a
deliberate experiment in keyboard focus. Four rows alone would hardly justify it.

## Read the screen

After one Down press, the selection is the original 10-K filed on November 14.
On a wide display the right side shows the later 10-K/A for the same period.
Both full accessions and filenames fit. Only the list accepts movement.
There is no second pane to visit before returning to work.

![132 columns. The original 10-K ending in 000017 is selected. Its December amendment ending in 000018 appears alongside it.](wide.png)

At 80 columns, keep the list and move the detail below it. In a narrow
split terminal, show one full record at a time. This is the 40×10 projection
of the same selection, with styling removed.

```text
 EXAMPLE CO    CIK 0000000042
 OFFLINE SAMPLE     2 of 4

 > 10-K        Filed 2025-11-14
   Period end       2025-09-30
   Accession 0000000099-25-000017
   Primary   annual-2025.htm

 Up/Down select    / find form
 q or Esc quit
```

All three are explicit examples in [filings.tui.yaml](filings.tui.yaml).
The player now uses the 132×15, 80×16 and 40×10 test points as minimum sizes.
The short height makes the comparison easy to review. A tall terminal could
show more records in the same order. Resist filling it with unrelated panels.

**Counterexample.** Forcing the ordinary `original` layout to 40×10 made
the header read `CIK 000000OFFLINE SAMPLE`. The detail vanished. The tool
still returned a grid. The separate `compact` design preserves the complete
CIK and accession. A resize rule must choose the layout before drawing.
Also test intermediate widths, long names and wide characters in a real
terminal before deciding the thresholds.

## Give the field focus

From the original, press `/`, type `q`, then press Enter. The selection
marks the return point. The cursor and footer identify the input owner.
The error keeps the attempted query visible. No quit shortcut is advertised.

![The 80-column terminal shows q in the focused Form field, an explicit no-match message and Esc to cancel.](no-match.png)

Here is the same moment in [PlantUML Salt](filings.salt). This short
description is useful for discussing the fields and wording. Its illustration
cannot tell us how many terminal cells remain beside the cursor.

![Salt sketch with the original selected and the failed query q in a form field.](salt.png)

[Mono Designer’s version](mono/find.yaml) records that `query` is the only
focus target and the background is a summary. Its projection lists component
purposes and keys. In this experiment it did not print the filing rows, even
though the YAML included them.

## Follow the input

The diagram is a reading aid. [filings.scxml](filings.scxml) defines the
executable transitions. [traces.json](traces.json) records expected outcomes
independently. A screen name identifies a particular illustration. For example,
`noMatch` shows a miss from row 2 with query `q`. The model also accepts other
queries and remembers other starting rows.

```mermaid
stateDiagram-v2
    [*] --> Browse
    Browse --> Browse : arrows or Home or End
    Browse --> Find : slash
    Browse --> [*] : q or Esc
    state Find {
        [*] --> Editing
        Editing --> Editing : text or Backspace
        Editing --> NoMatch : Enter without an exact match
        NoMatch --> Editing : text or Backspace
        NoMatch --> NoMatch : Enter again
    }
    Find --> Browse : Esc restores previous row
    Find --> Browse : Enter selects first exact match
```

| Input | List owns input | Field owns input |
| --- | --- | --- |
| Up / Down | Move one, stop at either end | Ignore in this experiment |
| Home / End | First / last record | Ignore in this experiment |
| `/` | Start with an empty query | Append a slash, as in `10-K/A` |
| `q` | Finish | Append a lowercase q |
| Backspace | Ignore | Remove the last ASCII character |
| Enter | Ignore | Jump to first exact form in display order, ignoring case. Preserve the query on a miss. |
| Esc | Finish | Discard the query and restore the previous row |

The chart uses shallow history to remember the active child of `browse`.
Internal transitions within `find` preserve the query. Leaving `find` clears
it. An empty submission counts as a miss. Choosing `10-K` goes to the first
original, even when starting on the prior year. Finding a form leaves all
rows visible.

**Try to break the design.** From `noMatch`, Backspace then `8-k` and
Enter should show the 8-K with an unavailable primary document. Esc instead
should restore the 10-K. After cancellation `q` quits. When entering
`10-K/A` the second slash must stay inside the field. These cases distinguish
a real input model from an ordered slideshow.

## Reproduce the comparison

The images, source and traces can be read offline without installing any
tool. The following optional experiments use a disposable directory. First
setup downloads tools. Once prepared, rendering and replay use local files.
They are outside the Stack build and CI.

### Set up from the repository root

Tested with Node 24.22.3, npm 11.19.1, OpenJDK 21 and Linux.
[TUI Studio](https://github.com/marcus/tui-studio/tree/001147d099c9cede141bc9468d344c679a4ffe71)
and [scxmljs](https://scxmljs.tinyactors.dev/docs/getting-started/) are
separate tools. Keep this shell open for the following commands.

```sh
design="$PWD/docs/mockups"
lab=$(mktemp -d)
cp "$design"/filings.tui.yaml "$design"/filings.scxml "$design"/traces.json "$lab/"
cd "$lab"
git clone https://github.com/marcus/tui-studio.git studio
git -C studio checkout --detach 001147d099c9cede141bc9468d344c679a4ffe71
(cd studio && npm ci && npm run build)
npm install --ignore-scripts --save-exact @tinyactors/scxmljs@0.6.0
```

### Preview or compare layouts

```sh
studio/bin/tui.js check filings.tui.yaml
studio/bin/tui.js render filings.tui.yaml --state original
studio/bin/tui.js render filings.tui.yaml --state original --cols 40 --rows 10
studio/bin/tui.js render filings.tui.yaml --state compact
studio/bin/tui.js render filings.tui.yaml --state wide
```

To review all eight screens together, run the following in the lab directory.
Point the server at a folder containing only the board. Otherwise the file
picker can open the unrelated JSON traces as a blank screen.

```sh
mkdir -p board
cp filings.tui.yaml board/
studio/bin/tui.js serve board
```

Follow the local address it prints. Keep the dimensions from the file. The
canvas listens to its own navigation keys. It does not send them to the
filing model. Stop the server with Ctrl+C. To try a change, edit the board
copy and copy it back to the lab directory before checking cells.

### Replay six input sequences

Each JSON step is `[key, expected leaf state, expected query]`. Omitted
queries mean the empty string. Single ASCII characters arrive as `char` with
a string payload. Named keys are events. The observer maps normal completion
to `closed` because the interpreter has exited the final state by then.

```sh
node --input-type=module <<'JS'
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { createSession } from "@tinyactors/scxmljs";
const xml = readFileSync("filings.scxml", "utf8");
const trials = JSON.parse(readFileSync("traces.json", "utf8"));
for (const [name, steps] of Object.entries(trials)) {
  const s = await createSession(xml);
  try {
    s.start();
    assert.deepEqual(s.activeStateIds(), ["browse", "amendment"]);
    for (const [key, leaf, query = ""] of steps) {
      if (key.length === 1) s.send("char", key);
      else s.send(key);
      await s.settled();
      const actual = s.status === "done" ? "closed" : s.activeStateIds().at(-1);
      assert.deepEqual([actual, s.snapshot().query], [leaf, query], name + " / " + key);
    }
    console.log("PASS", steps.length, name);
  } finally { s.dispose(); }
}
JS
```

### Check the rendered cells

The following example checks identity, selection, the input prompt and
important filenames. It inspects the rendered cells, so changing a width
can fail a check even if every string still appears in the source.

```sh
node --input-type=module <<'JS'
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { compileDocument } from "./studio/dist/index.js";
const source = readFileSync("filings.tui.yaml", "utf8");
const { screens } = compileDocument(source);
const lines = s => s.cells.map(row => row.map(c => c.char).join(""));
const ids = { amendment: "25-000018", original: "25-000017", current: "25-000016",
              prior: "24-000011", wide: "25-000017", compact: "25-000017",
              editing: "25-000017", noMatch: "25-000017" };
assert.deepEqual(screens.map(s => s.name).sort(), Object.keys(ids).sort());
for (const s of screens) {
  const rows = lines(s), text = rows.join("\n"), id = "0000000099-" + ids[s.name];
  const size = { wide: [132,15], compact: [40,10] }[s.name] ?? [80,16];
  assert.deepEqual([s.viewport.cols, s.viewport.rows], size);
  assert.ok(text.includes("0000000042") && text.includes("OFFLINE SAMPLE"));
  const marked = rows.filter(row => row.includes("> "));
  assert.equal(marked.length, 1);
  assert.ok(s.name === "compact" ? text.includes(id) : marked[0].includes(id));
  if (["editing","noMatch"].includes(s.name)) {
    assert.ok(text.includes("Esc cancel") && !text.includes("quit"));
    if (s.name === "noMatch") assert.match(text, /q│[\s\S]*No exact match/);
  } else {
    assert.ok(text.includes("q or Esc quit"));
    assert.ok(rows.some(row => row.includes("Accession") && row.includes(id)));
  }
  if (s.name === "current") assert.match(text, /Primary +unavailable/);
  if (s.name === "wide") assert.ok(text.includes("annual-2025.htm") && text.includes("amend-2025.htm"));
  console.log("PASS", s.name);
}
JS
```

### Recreate the illustrations and structural sketch

The two terminal images use the tool’s SVG output and the Linux
`gdk-pixbuf-thumbnailer` renderer. The Salt comparison uses
[PlantUML 1.2025.4](https://repo.maven.apache.org/maven2/net/sourceforge/plantuml/plantuml/1.2025.4/).
Fonts and rasterization may vary.

```sh
studio/bin/tui.js screenshot filings.tui.yaml --state wide -o wide.svg
studio/bin/tui.js screenshot filings.tui.yaml --state noMatch -o no-match.svg
gdk-pixbuf-thumbnailer -s 1500 wide.svg wide.png
gdk-pixbuf-thumbnailer -s 1500 no-match.svg no-match.png
curl -fsSLo plantuml.jar https://repo.maven.apache.org/maven2/net/sourceforge/plantuml/plantuml/1.2025.4/plantuml-1.2025.4.jar
java -Djava.awt.headless=true -jar plantuml.jar -failfast2 -Sdpi=200 -tpng -pipe < "$design/filings.salt" > salt.png
```

[Mono Designer 0.3.0](https://github.com/coreyt/monospace-design-tui/tree/866322e8a4d799686b76f390cfb28ce80c6c3bef)
was tested separately in a disposable Python environment. It is optional
for comparing the alternatives. No Python tool is needed for either check above.

```sh
git clone https://github.com/coreyt/monospace-design-tui.git mono
git -C mono checkout --detach 866322e8a4d799686b76f390cfb28ce80c6c3bef
python3 -m venv mono-env
mono-env/bin/pip install -e ./mono/mono-designer
mono-env/bin/mono-designer project "$design/mono/find.yaml"
mono-env/bin/mono-designer lint "$design/mono"
```

### What was verified

Eight named views compiled and passed the cell checks. Six independent
traces passed all 54 steps. Salt rendered the failed lookup. Mono Designer
projected the form and reported no lint issues after the focus correction.

These original checks tested the specifications separately. The
[player tests](../brick-and-the-mockup.md#evidence-and-remaining-work)
add live keyboard input, bracketed paste, bounded queries and resize.
Composed characters, changing data and speech output remain open. No
analyst sessions, Brick implementation or SEC calls were involved.
