# Color that helps a reader find the right filing

**Research and measured example · 30 December 2026 · [Issue #6](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/6)**

The highest-value distinction on this screen is **which record is selected
and which control is listening**. Those can differ. The selected filing
remains visible while Find owns the keyboard. Next in importance are a
failed query and missing evidence. The color of a form code should convey
no opinion about the issuer.

![Blue selection with a visible pointer, text cursor and pink no-match message.](generated/no-match.png)

Try `./play --generated` and then `./play --generated --mono`. Press Down,
type `/q`, press Enter, then Esc. Select the 8-K. Can you answer all three
questions in both versions?

* Which accession would I quote?
* Will `q` type or quit?
* Is there a filename, and did the last search succeed?

## What the evidence supports

| Evidence | Finding and boundary | Design consequence |
| --- | --- | --- |
| [Van Laar and colleagues, Applied Ergonomics, 2002](https://pubmed.ncbi.nlm.nih.gov/12160341/) | Eighteen participants searched control-room-like displays. Colors arranged into perceptual layers yielded faster search than either monochrome or maximally distinguishable colors. The latter two did not significantly differ. Error rates did not significantly differ, and presentation order mattered. | Test selective emphasis against a plain version. More distinct hues are no guarantee of better search. This was a small study in another domain. |
| [Bazley, Cronqvist and Mormann, Management Science, 2021](https://doi.org/10.1287/mnsc.2020.3747) · [abstract](https://ideas.repec.org/a/inm/ormnsc/v67y2021i9p5616-5641.html) | Eight experiments found effects of red financial displays on preferences, expectations or trading decisions. Effects varied with color vision and cultural context. The experiments did not test filing identification. | Avoid implying a positive or negative financial judgment with red or green. A 10-K/A is a document category. Reserve a conspicuous error treatment for the reader’s failed action. |
| [FAA human factors guidance on color](https://hfcc.dot.gov/publications/docs/GeneralGuidance/zz_FAA_GeneralGuidanceDoc_Chapter_03_Section_07.html) | Consistent meanings, restrained alert coding and redundant cues help maintain salience. Aviation guidance is an analogy here. | One vocabulary across the list, detail, prompt, help and future GUI. Keep exceptions scarce. |
| W3C guidance on [use of color](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html), [text contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) and [non-text contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html) | Color needs another visible means of conveying information. WCAG AA specifies 4.5:1 for ordinary text and 3:1 for certain meaningful non-text features against adjacent colors. Requirements have scope and exceptions. | Use these as design benchmarks on the authored cell grid. This terminal experiment establishes no WCAG conformance claim. |

A finance display must distinguish category, magnitude, direction and
status. Use form text and ordering for category. Show a signed value,
currency, scale and comparison period for change. Make favorable or
unfavorable judgments only with an explicit business rule. A higher number
can mean higher revenue or higher cost. For graphs, label edges and node
types and provide an equivalent relationship list. For trees keep indentation,
expand markers and group labels. None of these meanings needs a rainbow.

## Who owns the colors?

| Tool | What is expressible | What to verify |
| --- | --- | --- |
| TUI Studio [themes](https://github.com/marcus/tui-studio/blob/001147d099c9cede141bc9468d344c679a4ffe71/src/engine/colors.ts), [components](https://github.com/marcus/tui-studio/blob/001147d099c9cede141bc9468d344c679a4ffe71/src/engine/components.ts) and [buffer](https://github.com/marcus/tui-studio/blob/001147d099c9cede141bc9468d344c679a4ffe71/src/engine/buffer.ts) | Named palettes, foreground/background markup, emphasis and element-specific selection/cursor defaults. ANSI and SVG derive from styled cells. | Inspect the **final cell pair**. A list item override can replace the selected foreground. A focused input has a different background from the panel. |
| [Brick AttrMap](https://github.com/jtdaugherty/brick/blob/2.9/src/Brick/AttrMap.hs) and [Themes](https://github.com/jtdaugherty/brick/blob/2.9/src/Brick/Themes.hs) | Hierarchical attribute names inherit partial attributes. A theme can layer customizations over defaults. | Map semantic roles to attributes. Test combined states and overrides. Applying a foreground to a selected row can break contrast. |
| [Vty 6.4](https://hackage-content.haskell.org/package/vty-6.4/docs/Graphics-Vty-Attributes-Color.html) | `NoColor`, `ColorMode8`, `ColorMode16`, `ColorMode240` and `FullColor`. Actual output depends on the backend and terminal. | A future Brick renderer should choose a palette appropriate to the output, including a deliberate monochrome style. Test terminal defaults and remapped palettes separately. |
| [SCXML](https://www.w3.org/TR/scxml/) | The active state, transition outcomes and data such as `noMatch` and `selected` indicate what happened. | Resolve roles during rendering. Never let a literal hue decide whether an action is allowed. |
| [Monospace design standard `5](https://github.com/coreyt/monospace-design-tui/blob/866322e8a4d799686b76f390cfb28ce80c6c3bef/monospace-tui-design-standard.md#5-color-system) and [Mono Designer screen model](https://github.com/coreyt/monospace-design-tui/blob/866322e8a4d799686b76f390cfb28ce80c6c3bef/mono-designer/mono_designer/models/screen.py) | The design guide explicitly recommends semantic roles and redundant cues. The inspected structural model and ASCII projection do not provide a resolved terminal color grid. | Use the guide for review. A passing structure lint cannot establish contrast. |
| [PlantUML Salt](https://plantuml.com/salt) and [Creole styling](https://plantuml.com/creole) | Illustrations can communicate emphasis and styled text. | Verify terminal rendering independently. A diagram does not exercise terminal colors, clipping or focus. |
| [Design Tokens Community Group format](https://www.designtokens.org/tr/2025.10/format/) | Typed values and aliases can exchange named design decisions across tools. | Consider a generated token file if a GUI needs the same roles. For the spike a small Haskell sum and a theme name are enough. |

## The EDGAR experiment

The [model](../design/Model.hs) maps unavailable evidence to `warning`,
a miss to `error` and the selected label to `accent`. Studio supplies
the palette, selected row, input background and cursor. Keep this
division explicit when moving to Brick.

| Situation | Generated treatment | Independent cue |
| --- | --- | --- |
| Current filing | Blue pointer and tinted row with white bold text | `>`, ordinal position, full accession and matching detail |
| Find owns input | Blue caret in a field, mode-specific help | `Form` label, vertical cursor, Enter, Backspace and Esc actions |
| Failed lookup | Rose message | “No exact match in this sample.” Draft remains editable. |
| Missing primary document | Amber value | “unavailable in this sample” replaces the previous filename |
| Amendment and original | Ordinary text at equal priority | `10-K/A` versus `10-K`, dates and explicit “Same period” context |

During Find the pointer records the return point. The caret and command
line communicate current focus. In a compact field the selected accession
is sufficient context. An absent document is a property of the sample.
A failed lookup is a response to an action. Conflating those states into
one red row would make recovery harder.

### Measuring the actual colors

The original experiment uses Nord. The generated one uses Tokyo Night.
The following are computed sRGB luminance ratios from the pinned Studio
palettes. Values are rounded for display only. The Nord error and warning
rows are **candidate** pairs. The original board did not apply those roles
to the messages.

| Pair | Nord | Tokyo Night | Tokyo Night foreground / background |
| --- | ---: | ---: | --- |
| Body text | 10.84 | 10.59 | `#c0caf5` / `#1a1b26` |
| Selected text | 7.49 | 12.22 | `#ffffff` / `#283457` |
| Pointer on selection | 4.31 | 4.85 | `#7aa2f7` / `#283457` |
| Caret on input | 4.31 | 4.83 | `#7aa2f7` / `#2f3549` |
| Failed search | 3.05 | 6.46 | `#f7768e` / `#1a1b26` |
| Unavailable | 8.00 | 8.55 | `#e0af68` / `#1a1b26` |
| Selection fill against body | 1.45 | 1.40 | `#283457` / `#1a1b26` |

There is a trap in the last row. The white selection text is easy to read
against its fill, yet the fill by itself barely differs from the surrounding
background. The **pointer** makes selection discernible. A global measurement
of normal text alone would miss this problem.

[The automated check](../mockup/test.mjs) converts each sRGB channel to
linear light, weights red, green and blue by 0.2126, 0.7152 and 0.0722 and
divides the lighter luminance plus 0.05 by the darker plus 0.05. It checks
nonblank cells in eight successive frames at three sizes and verifies
specific role locations. The lowest observed occupied-cell ratio was
**4.83:1**. This includes the caret. Empty fill areas are outside that
check and reviewed separately above.

### What reaches the terminal

The player can use Studio’s truecolor ANSI output or draw the same cell
characters with no styling. `--mono` and a nonempty [`NO_COLOR`](https://no-color.org/)
select the latter. Terminal controls for position, paste, cursor visibility
and cleanup remain necessary. The current driver does not automatically
quantize to 8, 16 or 256 colors. Prefer monochrome if a terminal remaps
colors poorly.

```sh
npm --prefix mockup test
bash mockup/terminal-test.sh --generated
bash mockup/terminal-test.sh --generated --mono
NO_COLOR=1 bash mockup/terminal-test.sh --generated
```

The terminal test checks for styled cells in monochrome and drives the
lookup through paste, resize, cancellation and exit. It cannot measure
a physical monitor. Fonts, anti-aliasing, ambient light, user palette
overrides, reverse video and terminal multiplexers can change perception.
Removing color does not provide screen-reader semantics.

## What to test with readers

Run the [filing field test](filing-field-test.md) in color and monochrome
using the **same generated layout**. Counterbalance order and use equivalent
unseen records to limit memory effects. Do not compare the two different
boards as if color were their only difference. Record wrong accessions,
confusion between amendment and original, failed-search recovery, time
to recognize a missing document and keystrokes. Ask where the reader
thought focus was before pressing `q`. Look at error rates before speed.
Include people with different color vision and terminal settings. These
are proposed trials. The contrast measurements are not user-study results.
