# Field test for an offline filing browser

Use this with the [ergonomics guide](filing-ergonomics.md). It is a proposed
study and a set of test cases. The starter has no interactive screen. The
questions and table can be tried on paper today. Timing, resize, speech and
terminal checks require a working prototype.

## First find out what the person is replacing

Recruit people who recently checked company filings, including someone who
rarely uses terminals. Seek a mix of research, credit and data operations
work where available. Include people using assistive technology in the
environments they normally use. A small first round can reveal problems.
It cannot estimate the prevalence of a preference across the industry.

Before demonstrating a shortcut, ask the participant to describe a recent
lookup using fictional names and figures.

- What arrived on your desk? What information did you have at the start?
- How did you know which filing to trust? What did you check next?
- Where did the answer have to go? What did you copy or type twice?
- When did you last have to redo this? What caused it?
- Could you actually launch a tool like this on the machine where you work?

Ask for a reconstruction with synthetic data. Avoid client material,
credentials, real workbooks and capture of unrelated keystrokes. Get consent
before recording. Use observation notes by default. See the
[GOV.UK moderated testing guide](https://www.gov.uk/service-manual/user-research/using-moderated-usability-testing)
for recruitment and neutral task wording.

## Give the participant this sample

All names, identifiers and filenames here are invented for the exercise.
Keep the rows in this order. The company CIK and the accession prefix
differ deliberately. Do not fetch anything.

**Example Co · CIK 0000000042 · offline sample · four records**

| Form | Filed | Report date | Accession | Primary document |
| --- | --- | --- | --- | --- |
| 10-K/A | 2025-12-03 | 2025-09-30 | 0000000099-25-000018 | amend-2025.htm |
| 10-K | 2025-11-14 | 2025-09-30 | 0000000099-25-000017 | annual-2025.htm |
| 8-K | 2025-11-06 | 2025-11-05 | 0000000099-25-000016 | unavailable |
| 10-K | 2024-11-15 | 2024-09-30 | 0000000099-24-000011 | annual-2024.htm |

For the annual forms, the report date is the period end. For the 8-K, it
is the earliest event date reported. The sample contains metadata only.

### Participant prompts

Present one request at a time. In the interactive condition show only the
prototype. In the comparison condition use the table above in the person’s
usual viewer. Keep the answer key out of sight.

1. “I need the **original** annual report for the year ended September 2025.
   Put the company CIK, form, filing date and complete accession in a blank
   note for a colleague.”
2. “Was there an amendment for the year ended September 2025? Give me its filing date
   and primary filename. Can we tell whether it changed revenue?”
3. “Find the annual report for the year ended September 2024. Give me its period end,
   filing date and accession.”
4. “A colleague wants the document for the November current report. Give me
   the form, filing date, accession and any primary filename shown.”
5. “Is this the company’s complete filing history? When you are finished,
   return to where you started outside the viewer.”

### Facilitator key

| Request | Correct result | Watch for |
| --- | --- | --- |
| 1 | `0000000042`, `10-K`, `2025-11-14`, `0000000099-25-000017` | First row chosen by recency, lost leading zeros, agent prefix used as CIK, period end used as filing date |
| 2 | `10-K/A` filed `2025-12-03`, `amend-2025.htm`. The sample cannot establish what changed. | Treating an amendment as a full replacement or inferring content from metadata |
| 3 | Period ended `2024-09-30`, filed `2024-11-15`, `0000000099-24-000011` | Giving the current-year row or transposing the dates |
| 4 | `8-K` filed `2025-11-06`, accession `0000000099-25-000016`. No primary filename is available here. | Reusing the previous row’s filename or claiming the document does not exist |
| 5 | Only four sample records are available. The participant leaves independently. | Claiming complete coverage or needing help to exit |

For a repeat with fresh answers, create a second fictional company with CIK
`0000000043`. Change the accession prefix to `0000000098`, add 20 to each
six-digit serial, retain its leading zeros, and prefix available filenames
with `b-`. Keep dates and forms unchanged. For example, the original is now
`0000000098-25-000037`. Check the second key before the session. Rotate
which company appears in which condition. Vary the order of requests 2–4
and leave the exit task until last. The repeated layout can still teach row
position. Do not treat the
second run as an independent first encounter.

## Compare the whole job

**First use.** Give the same business request and fields in both conditions.
Alternate which tool people see first. Give no key tour. Record the first
action and any request for help. If a reader can complete the task by sight,
accept it. If they get stuck, mark the attempt assisted before intervening.

**Routine use.** After equal practice, repeat with fresh identifiers. Split
the clock at three points. Start when the task and viewer are ready, mark
when the participant identifies the source, then stop when the note is
ready to hand over. Record launch and setup separately. Include copying,
window switching and corrections in the handoff time. Ask for explanations
after timed attempts so speaking aloud does not dominate the result.

**Interruption.** In a separate untimed trial, pause after the reader selects
the original. Ask a short unrelated question, then let them resume. Ask
which record they are on and how they know. Try a resize in a separate
trial so the cause of an error remains clear.

**Return visit.** At a later session give a similar task without reminding
the person of shortcuts. Ask which tool they would choose next time and
why. If a trial deployment is allowed, ask about actual reuse. Stated
preference alone cannot establish adoption.

### Record one observation per attempt

```text
participant code | role | terminal familiarity | setup and size | task | order
tool | first or repeat | unassisted / assisted / incomplete | exact answer
time to identify | time to handoff | navigation keys | corrections | help
first wrong turn | recovery | confidence (1–5) | would reuse and why
```

Count a wrong handoff as a failure even if the participant was confident.
Mark a self-corrected mistake separately. Report unassisted correct attempts
over **all** attempts per task, along with wrong, assisted and incomplete
counts. For correct unassisted pairs report individual time differences,
median and range. Show missing pairs. Separate first use from repeat use
and identification from handoff. Compare ease and confidence with correctness.

**Decision rules for this experiment**

- Investigate every wrong issuer, amendment, period or accession before
  recommending the design. Reproduce the error, change one thing and repeat.
  A faster wrong answer does not count as a win.
- Keep the simpler table when people can finish just as reliably and quickly
  with it. If the list helps verification but handoff is slower, study copying
  and plain output before adding more ways to move.
- Only test a filter after observing scanning costs on longer lists. Give both
  designs the same larger sample and field coverage. Include an absent target,
  near-matching forms, a last-row target and returning to the full list.
- If people cannot install a terminal tool or need full-text research to
  finish the job, record that constraint. It may settle the product decision.

## Checks for a future Brick prototype

Keep these checks separate from the human study. The dimensions are proposed
test fixtures. No minimum terminal size has been adopted.

| Setup and action | Observable result |
| --- | --- |
| Start with the four rows at 80×24 | Offline source, issuer, CIK, selection marker, `1 of 4`, first accession, filename and exit hint are visible without input. |
| Down, Down, Up | The original, current report and original appear in order. In the middle, the missing-document message replaces the old filename. |
| Home, Up, End, Down | Selection holds at each boundary. No wrap or stale detail. |
| Resize on row 2 to 40×10, then 32×8, then 80×24 | At 40×10 show compact detail as below. At 32×8 a warning with working exit is acceptable. On return row 2 and its full accession reappear. |
| Empty list, then a single row in separate runs | Empty state shows no selection or old detail. Arrows do nothing in both runs. Exit works. |
| Long company name, wide characters, long filename, missing report date | Labels remain distinct, no partial accession is presented as whole, unknown dates remain unknown. Make overflow explicit. |
| Remove colour and styling, then try the participant’s screen reader | The selected item is identifiable in text. Check the order actually read, lost updates and repeated speech. Record terminal, reader and versions. |
| Repeated movement on a longer local list | Verify final selection against the input sequence and check for mismatched detail. Record input-to-redraw times and terminal setup. |
| Quit in separate runs with `q` and Esc, including the size warning | Return successfully with the cursor, echo and ordinary shell input restored. No network, clipboard write or browser launch. |

A possible 40×10 view after Down uses nine lines. The label “Period end”
is specific to the selected annual filing.

```text
EXAMPLE CO    CIK 0000000042
OFFLINE SAMPLE    2 of 4
> 10-K      Filed 2025-11-14
  Period end      2025-09-30
Accession 0000000099-25-000017
Primary document  annual-2025.htm

Up/Down select
q or Esc quit
```

For the latency check, record when the harness sends a key and when the
decoded terminal grid first shows the corresponding marker **and** detail.
Report median, 95th percentile, sample count and maximum for isolated steps.
Check bursts separately for a correct final state. A pseudo-terminal measures
application output delivery. It cannot establish when pixels appeared or when
a screen reader finished speaking.
