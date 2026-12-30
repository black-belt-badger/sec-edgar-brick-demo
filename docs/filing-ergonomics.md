# Finding the right EDGAR filing with fewer keys

**Design research · 29 December 2026 · [Issue #3](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/3)**

A colleague asks, “Which is the original annual report for the year ended September
2025? I see an amendment.” If you take the newest filing, you may hand over
the amendment instead of the original.

**Start with one list and a read-only preview.** Show the dates and the exact
form side by side. Give the first row a preview immediately. One arrow press
should reveal the next filing’s full reference. Keep the list in place while
the reader checks the reference against the request.

This is a proposal for the [deferred walkthrough](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/2).
[This executable](../app/Main.hs) still prints an introduction and usage.
The [field test](filing-field-test.md) has the example data, comparison tasks
and scoring rules. No users have evaluated this proposal.

## A decision someone can make at a glance

Here is a **synthetic** case. A credit analyst is checking the source for a
memo. The request names the original annual report. The later amendment and
the original cover the same period.

```text
EXAMPLE CO   CIK 0000000042   OFFLINE SAMPLE   2 of 4
  Form     Filed        Report date  Accession
  10-K/A   2025-12-03   2025-09-30   0000000099-25-000018
> 10-K     2025-11-14   2025-09-30   0000000099-25-000017
  8-K      2025-11-06   2025-11-05   0000000099-25-000016
  10-K     2024-11-15   2024-09-30   0000000099-24-000011

10-K   Filed 2025-11-14   Period end 2025-09-30
Accession 0000000099-25-000017
Primary document  annual-2025.htm
Up/Down select   Home/End first/last   q or Esc quit
```

This is the screen **after one Down press**. A reader can also see an
amendment immediately above the selected original. Neither its presence nor
its date tells us which figures it changed. That question requires reading the
filing. The walkthrough ends at identifying it.

Three design choices do most of the work.

1. **Make the difference visible before selection.** Keep `/A` in the form
   column and label each date. Changing one date column between meanings
   forces the reader to remember which date is on screen.
2. **Leave the evidence beside the answer.** Align comparable fields in
   fixed positions. Use the same row for the marker, detail and counter.
   The reader can resume after an interruption without opening anything.
3. **Stop when the task is done.** A reference check needs no menu,
   confirmation, browser launch or network call. For a known list that
   someone just wants as text, the existing demo’s
   [`--summary`](https://github.com/black-belt-badger/sec-edgar-demo/blob/5e1cb0a237d5b816553fe81d33255d9bf6931eee/README.md)
   already prints form, filing date and accession in source order. It omits
   the period and document.

## Do professionals actually do this?

There is good evidence for repeated research in EDGAR. Evidence for choosing
a TUI still has to come from the people doing the work.

- Gibbons, Iliev and Kalodimos linked EDGAR activity to brokerage houses.
  The [published study in Management Science (2021)](https://pure.psu.edu/en/publications/analyst-information-acquisition-via-edgar/)
  reports EDGAR use in **24% of estimate updates**, with **eight filings viewed
  on average** when used. This motivates testing a sequence of inspections.
  Eight requests need not be adjacent rows or even one continuous session.
- [IQ from IP](https://www.nber.org/papers/w24801) studied EDGAR traffic
  from 2004–2015 and found persistent monitoring of particular firms and
  insiders by institutional investors. Test a return visit as well as a
  first look. A saved watchlist would be premature for a single-issuer sample.
- The [SEC’s investor guide](https://www.sec.gov/search-filings/edgar-search-assistance/using-edgar-research-investments)
  describes research by company and form. An analyst starting with an
  unknown company, searching filing text or checking an exhibit needs more
  than this list. Compare against the tool they already use for that job.

Server logs cannot tell us whether someone used a mouse, copied a reference,
or would be allowed to install a terminal program at work. A bank credit
review, an equity research update and a data operations reconciliation are
**interview candidates**. Ask each person to reconstruct their last lookup
before assuming these are the same job. If the costly step is transferring a
reference into a workbook, saving one navigation key will have little effect.

### What must survive a narrow screen

| Distinction | Evidence | Display rule |
| --- | --- | --- |
| Company and submission | The [SEC’s accession explanation](https://www.sec.gov/search-filings/edgar-search-assistance/accessing-edgar-data) notes that the submitter can be a filing agent. | Show the company name and Central Index Key (CIK) from the company record. Show the complete accession separately. Never infer the company from its prefix. |
| Filed and period end | The [2024 Starbucks filing](https://www.sec.gov/Archives/edgar/data/829224/000082922424000057/0000829224-24-000057-index.htm) was filed on 2024-11-20 for the period ending 2024-09-29. | Use separate labels. If the period is missing, show “unavailable”. Never fill it from the filing date or filename. For [Form 8-K](https://www.sec.gov/about/forms/form8-k.pdf), use “Event date” in detail. |
| Original and amendment | This [10-K/A explanatory note](https://www.sec.gov/Archives/edgar/data/1487371/000119312511328873/d264013d10ka.htm) identifies a specific limited correction. | Preserve the form verbatim. Keep both submissions. Avoid a derived “current version” badge or a guess about what changed. |
| Filing and document | The same [SEC filing index](https://www.sec.gov/Archives/edgar/data/829224/000082922424000057/0000829224-24-000057-index.htm) lists a primary document, exhibits and complete submission text separately. | Label the primary filename. If absent, keep the filing and say “Primary document unavailable”. |
| Sample and history | [SEC submissions data](https://www.sec.gov/search-filings/edgar-application-programming-interfaces) can refer to additional historical files. | Keep “offline sample” visible. Say “No filings in this sample”. A missing row says nothing about the company’s full history. |

## What the working browser already gets right

The baseline is the separate [`sec-edgar-demo` browser](https://github.com/black-belt-badger/sec-edgar-demo/blob/5e1cb0a237d5b816553fe81d33255d9bf6931eee/app/Main.hs)
from commit `5e1cb0a237d5b816553fe81d33255d9bf6931eee`. Its
[recorded data](https://github.com/black-belt-badger/sec-edgar-demo/blob/5e1cb0a237d5b816553fe81d33255d9bf6931eee/fixtures/submissions.json)
contains two 10-Ks and both report dates. Its
[detail formatter](https://github.com/black-belt-badger/sec-edgar-demo/blob/5e1cb0a237d5b816553fe81d33255d9bf6931eee/src/Demo/Filings.hs)
shows form, filing date, accession and primary URL. The report date does
not appear in that view. No shortcut can recover a field the view omits.

**Reproduction.** Build that revision with `stack build`, run
`stack exec sec-edgar-demo -- --summary`, then `stack exec sec-edgar-demo`
with the recorded default. I used Linux, tmux 3.5a, Brick 2.9 and Vty 6.4.
The observations below come from the rendered terminal cells. The browser ran offline.

| Probe | Observed in the recorded browser | Implication for the walkthrough |
| --- | --- | --- |
| Start at 80×24, press Down | The preview moved from the accession ending `000114` to `000057` with no Enter. The URL ended on screen at `sbux-2024092`. | Keep immediate preview. A link that looks complete can still be wrong when copied. |
| Resize to 60×12, then 40×10 | At 40 columns the highlighted row ended at `0000829224-24-00`. The detail still had the complete accession. | Remove an entire optional column before cutting an identifier. Keep a labelled full value in detail. |
| Return to 80×24 and press `q` | The same 2024 filing was selected. Exit status was zero. | Preserve the selection across layout changes. |
| Start at 120×24, try Up, End, Down, Home, Down | The edges held. The wide view showed `sbux-20240929.htm` in full on the older row. | Keep predictable boundaries. Test with the real length of the longest field. |
| Shrink to 32×8 and press Esc | The list rows disappeared and the quit hint was clipped. Esc still exited successfully. | Give a readable size warning and keep an exit key active. |

These observations apply to one terminal setup. They establish how the
layout behaves. Analyst performance remains unmeasured.

## The cost of a lookup

Count **logical key events after the first stable screen**. Count repeated
arrows individually. Count leaving the program separately. Reading, deciding,
correcting a transcription and switching to a workbook still take time.
These are predicted paths through the synthetic case, with row 1 selected.

| Goal | Inline preview | Alternative with a separate detail screen |
| --- | --- | --- |
| Check row 1’s primary filename | 0 keys | Enter, 1 |
| Check row 2’s primary filename from the list | Down, 1 | Down Enter, 2 |
| Check filename availability on rows 1–3, ending on the third detail | Down Down, 2 | Enter Esc Down Enter Esc Down Enter, 7 |
| Check the primary filename on row 4 | End, 1 or Down three times | End Enter, 2 for detail |
| Recover from overshooting row 2 by one | Up, 1 | Up, 1 while still in the list |
| Leave from the list | `q` or Esc, 1 | `q` or Esc, 1 |

The comparison assumes that the other design shows the filename only after
Enter, with Esc returning to the same row. If it also provides Next inside
detail, the three-file path falls to three keys. If all the user needs is an
accession already visible in a table, **reading any visible row costs zero
keys**. Do not count forced movement as a benefit of a preview.

For a longer list, compare the cost of reaching a **known** target.
A hypothetical case-insensitive exact form filter `/10-k` followed by Enter costs six
input events on a layout where each character needs one key. It ties six
Down presses if the first match is the target and no reset is needed. It
loses to End for the last row. It can win much earlier if it prevents
misreading dozens of rows. Measure the scan and the cost of clearing the
filter before adding it. Never silently merge `10-K` with `10-K/A`.

## What the research changes

| Evidence and limits | Consequence here |
| --- | --- |
| Card, Moran and Newell’s [Keystroke-Level Model](https://iiif.library.cmu.edu/file/Newell_box00072_fld05107_doc0001/Newell_box00072_fld05107_doc0001.pdf) predicts skilled execution of a known method. It includes mental preparation, hand movement and system response. | Use counts to expose unnecessary steps. The table above compares paths. A full KLM prediction requires more inputs. Time novices, reading and error recovery separately. |
| [Lane et al.](https://www.ruf.rice.edu/~lane/papers/hidden_costs.pdf) surveyed 251 experienced Word users. Many seldom used shortcuts. A [controlled practice study](https://pubmed.ncbi.nlm.nih.gov/26651347/) found that a shortcut advantage emerged with practice. Neither studied EDGAR. | Keep the obvious route short. Print the keys beside the task. Recheck unprompted use later before investing in expert aliases. |
| [Sellen, Kurtenbach and Buxton](https://www.billbuxton.com/ModeErrors.html) found that feedback reduced mode errors in editing experiments. Visual cues alone were less effective than some physical cues. | Start with one focusable list. If text entry arrives, give it a cursor and label, consume typing there and make Esc cancel. A typed `q` must stay in the query. |
| [Altmann, Trafton and Hambrick](https://pubmed.ncbi.nlm.nih.gov/23294345/) found that brief interruptions increased sequence errors in a laboratory task. [Shneiderman’s design rules](https://www.cs.umd.edu/users/ben/goldenrules.html) recommend reducing memory demands and making actions reversible. | Leave identity and position visible, avoid wraparound, and test a resume after interruption. The study’s numerical effect cannot be transferred to this task. |
| [W3C’s keyboard guidance](https://www.w3.org/WAI/ARIA/apg/practices/keyboard-interface/) describes when automatic selection helps and how latency can defeat it. [Nielsen’s response-time guidance](https://www.nngroup.com/articles/response-times-3-important-limits/) gives roughly 0.1 seconds as a perceptual reference. | Preview only local metadata. Measure input to consistent visible detail. If an operation would wait on the network or leave the application, give it a separate explicit action in a future product. |

## Established tools worth studying

These manuals establish how the products work. They do not prove which
design will win for a particular analyst.

| Tool | Try this interaction | What to borrow and where to stop |
| --- | --- | --- |
| [GNU nano](https://www.nano-editor.org/manual.html) | Look at the bottom help lines before typing. | Put the few useful actions in sight. Reserve the last line even on a short terminal. |
| [less](https://man7.org/linux/man-pages/man1/less.1.html) | Search with `/`, then repeat with `n` or reverse with `N`. | Reuse an existing query if search becomes necessary. Distinguish moving to a match from hiding nonmatches. |
| [fzf](https://github.com/junegunn/fzf#preview-window) | Move the highlight with preview enabled. | Make the detail follow the row. Compute it from local data. Fuzzy ranking is risky for two similar accessions. |
| [Tig](https://jonas.github.io/tig/doc/manual.html) | Open a commit diff from the log and observe what remains visible. | Keep the parent list for orientation. A second focus target earns its cost only when the detail itself needs navigation. |
| [VisiData](https://www.visidata.org/docs/freq/) | Use Shift+F on a column, then Enter on a frequency bin to inspect its rows. | If users need to discover which forms exist, counts with a route back to source rows may beat memorized filter syntax. Four records need neither. |
| [Excel](https://support.microsoft.com/en-us/accessibility/excel/keyboard-shortcuts-in-excel) | Compare stepping one cell with moving to the edge of a data region. | Offer both small steps and jumps. Plain arrows must suffice on laptops without convenient Home or End. |
| [Bloomberg Terminal](https://guides.library.yale.edu/Bloomberg/Bloomberg_Basics) | Type part of a security or function name and examine suggestions. | Let people recognize an issuer before committing to it if lookup is added. A small browser needs no command language or special keyboard. |

## Standards and accessibility in a terminal

Use [ISO 9241-11:2018](https://www.iso.org/standard/63500.html) to frame
usability in context. For this job, **effectiveness** means handing over the
right filing, **efficiency** includes time and corrections, and **satisfaction**
includes whether the reader trusts the result enough to use it again.
[ISO 9241-110:2020](https://www.iso.org/standard/75258.html) provides general
interaction principles. Apply them by making state understandable and errors
easy to reverse. [ISO 9241-210:2019](https://www.iso.org/standard/77520.html)
guides an iterative process with representative users. These are design
interpretations based on public descriptions, with no certification claim.

[WCAG 2.2](https://www.w3.org/TR/WCAG22/) addresses web content.
[WCAG2ICT](https://www.w3.org/TR/wcag2ict-22/) gives informative guidance for
non-web software. Use the following criteria as review prompts.

- **Keyboard and escape (2.1.1, 2.1.2).** Complete and leave the task with
  ordinary keys, no mouse, timed sequence or simultaneous chord. Test both a
  laptop and a terminal multiplexer. Preserve quit in a size warning.
- **Character shortcuts (2.1.4).** Scope `q` to list focus. Keep Esc as a
  separate exit. Evaluate disabling or remapping letter shortcuts for speech
  users. An extra exit key alone does not prevent accidental activation.
- **Colour and focus (1.4.1, 2.4.7, 2.4.11).** Combine a literal `>`, a row
  number and styling. In monochrome, verify which row will change and which
  region accepts input. Check that the selected row stays in view.
- **Errors and status (3.3.1, 4.1.3).** Distinguish an empty sample, an
  unavailable field and an unreadable sample in words. Check what is actually
  announced on selection changes. Updating cells does not guarantee speech.

[Accessibility of Command Line Interfaces](https://research.google/pubs/accessibility-of-command-line-interfaces/)
reports two studies with 12 developers using screen readers. Unstructured text
was a barrier. [GitHub’s CLI accessibility work](https://github.blog/engineering/user-experience/building-a-more-accessible-github-cli/)
explains why terminal output lacks many structural cues available on the web.
Test with a screen-reader user in their own setup. Try reading the selected
record as one labelled block in a stable order. Compare with linear text.
A plain summary that omits the very field needed for the task cannot establish
equivalent access.

## A small Brick design to test

[The Stack snapshot](https://www.stackage.org/lts-24.67/package/brick-2.9)
contains Brick 2.9. The starter currently depends only on `base`.
If the walkthrough is scheduled, begin with the
[versioned list widget](https://github.com/jtdaugherty/brick/blob/2.9/src/Brick/Widgets/List.hs)
and [Brick guide](https://github.com/jtdaugherty/brick/blob/2.9/docs/guide.rst).

- **One selection.** Use a one-line `Brick.Widgets.List` row. Derive the
  preview and counter from `listSelectedElement` on every draw. Use the
  selection flag supplied to `renderList` for the marker. With no selection,
  clear all prior details. If filtering ever rebuilds the list, retain identity
  by accession, never by the old numeric position.
- **One input owner.** Handle quit in browse state, then delegate navigation
  to `handleListEvent`. It already handles arrows, Home, End and paging.
  Keep page movement dependent on the viewport. The Vi handler is optional.
  Ignore unsupported keys without changing selection. Keep the preview passive.
- **One layout decision per draw.** Reserve the issuer, source, full selected
  accession and exit hint first. Drop duplicate columns and borders before
  sacrificing identity. Wrap a long filename at terminal cell boundaries or
  explicitly report that it needs a larger view. Never present a shortened
  identifier as complete. Preserve selection when a resize hides the list.
- **One testable boundary.** Pure functions can decide which fields fit,
  project the selected record and label missing data. Test the actual Brick
  handler, viewport and terminal restoration in a pseudo-terminal. A simulated
  list alone cannot catch the clipping observed above.

The [field test](filing-field-test.md) is the next decision point. If a
simple printed table is equally accurate and easier to use in the real
workflow, keep the table. Add interaction only for a demonstrated advantage.
