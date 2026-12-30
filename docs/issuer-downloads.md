# “Get everything for this CIK” without surprises

**Acquisition design · 30 December 2026 · [Issue #7](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/7)**

Give an analyst one action to **prepare an issuer for offline work**.
Before sending any request show the issuer, dates, material, local coverage
and budget. A single approval can cover many requests. No prompt per file.
A second approval is needed only if the requested scope or spending limits
would be exceeded. This is a proposed interaction, separate from the
[existing mockup](../README.md#play-the-mockup). No live retrieval was run.

## Short path, explicit boundary

From a selected issuer, `d` opens a **local** plan. Default to the previous
completed calendar year by filing date, all forms including amendments,
inventory only. Offer a saved preset on repeat visits. Use `y` for the
previous year, `3` or `5` for completed years, `a` for all available
history, `r` for an explicit interval and a distinct year-to-date choice.
These shortcuts are local to the plan. Show resolved dates before approval.
Use a labelled control for material and a separate choice of **fill missing**
or **check for changes**. Enter approves the visible bounded plan. Esc backs
out without traffic. Keep destructive keys out of this mode.

For example, the same company and four records as the [field test](filing-field-test.md),
with one primary document hypothetically already stored, could show this.

```text
PREPARE OFFLINE                                         LOCAL PLAN · no requests yet
EXAMPLE CO    CIK 0000000042                  Filed 2025-01-01 through 2025-12-31
All forms incl. amendments                    Inventory + primary documents
Known locally   3 filings · 1 saved · 1 missing file · 1 no URL in source
Inventory       Checked 29 Dec 2026 16:40 ET · no refresh selected
Will contact    www.sec.gov · 1 planned GET · size unknown
Limits          1 attempt · 25 MiB decoded · stop if exceeded
Enter fetch 1   f change material   c check for changes   Esc cancel
```

When there is **no inventory**, the count of documents is unknown. Show
“SEC discovery required” with the allowed hosts and an explicit upper
bound. Offer discovery only, or an opt-in bounded continuation, for
example 50 total attempts and 100 MiB decoded. These are illustrative
product budgets, not SEC limits. Stop and show the remaining plan before
exceeding either cap. If scope or issuer changes, invalidate the approval.
Unrelated work must never inherit it. No browser, analytics, ticker service
or linked resource should start while a user merely explores the plan.

**Fill missing** can make zero calls. It reports the age of the inventory it
used. **Check for changes** permits fresh discovery and reconciliation.
A downloaded file proves possession of a version. It does not prove that
the SEC still serves that version. A cached hit must never advance a
“checked with SEC” timestamp.

## Define the word “all”

Scope means filings in the specified CIK’s advertised filing history.
A reference to a company in another registrant’s exhibit is a separate
full-text research question. Do not promise every mention, every related
entity, every paper record or every artifact ever filed.

| Material | Source and unit of work | What the completion statement can mean |
| --- | --- | --- |
| Filing inventory | [Submissions API](https://www.sec.gov/search-filings/edgar-application-programming-interfaces), root and needed historical files | All selected, validated descriptors from this observed root were processed. No document text implied. |
| Primary documents | Validated primary URL for each selected filing | One principal document where a URL exists. List missing URLs separately. This does not include every exhibit. |
| Complete disseminated submissions | [SEC index paths and archive layout](https://www.sec.gov/search-filings/edgar-search-assistance/accessing-edgar-data) | Retrieve the indexed complete submission text for each accession. Preserve the package as captured. Extracting attachments and checking their manifest are additional tasks. |
| Individual exhibits or attachments | Enumerate the filing’s available components, including its accession directory when applicable | Name each requested component and outcome. Linked or incorporated-by-reference material can be elsewhere. Do not recursively crawl links. |
| Standardized financial facts | [Company Facts](https://www.sec.gov/search-filings/edgar-application-programming-interfaces), one company-wide payload | Whole-entity facts using supported non-custom taxonomies. Preserve units, periods, filing dates and accession links. This is not a complete reconstruction of every table, segment or custom tag. |

**Ship inventory first, then primary documents.** Keep facts optional.
Add complete packages and exhibits only after validating their source,
size limits and recovery independently. Disable unsupported choices and
name the limitation. An “everything supported” preset must enumerate its
contents. Downloading a primary and the full package can duplicate bytes.
Prefer extracting the primary from a verified package when equivalent.

### Dates and identity

* An as-of date of **30 December 2026** resolves last year to
  `[2025-01-01, 2026-01-01)` and three completed years to
  `[2023-01-01, 2026-01-01)`. Resolve relative presets once against
  the SEC calendar in America/New_York. Freeze those dates for retries.
  Filter on the supplied filing date, not the timestamp on the workstation.
* Fiscal year, period end, event date, filing date and time first observed
  are different. A report for 2024 filed in 2025 belongs to filing year
  2025. An amendment filed in 2026 is outside it. Offer “related filings
  outside scope” separately. Never silently expand a year. For facts,
  distinguish filtering by filing accession from filtering by fact period.
* Accept a validated positive CIK and preserve its ten-digit display.
  Show issuer identity before download. Never infer the issuer from the
  accession prefix, which can belong to a filing agent. Treat amendments
  as separate accessions. A shared period supports a comparison, not a
  conclusion about what changed.
* A ticker is a convenience lookup. Show the source and date of its mapping,
  handle ambiguity, and disclose any network lookup. Once selected, carry
  the CIK in the approved plan. A local miss is no authority to query SEC.

## Choose the retrieval strategy by scope

**One issuer or a short watchlist.** Use the [SEC’s public data APIs](https://www.sec.gov/search-filings/edgar-application-programming-interfaces).
They require no API key. The root at
`data.sec.gov/submissions/CIK##########.json` supplies at least the last year
or the most recent 1,000 filings, whichever covers more. A year measured back
from today does **not** ensure coverage of the previous calendar year.
Read the advertised `filings.files` descriptors too.

1. Acquire or select the root under the approved freshness policy. Bind
   the plan to its identity, observed time and digest. Preserve the recent
   rows. Multiple GETs do not form one atomic SEC snapshot.
2. Select descriptors overlapping the requested interval. For *validated
   inclusive* source dates the test is `from < endExclusive && to >= start`.
   Missing, reversed, inconsistent or untrusted ranges cannot justify a
   skip. Fetch conservatively within budget or mark the scope incomplete.
   Never assume the file order, suffix or first recent date proves coverage.
3. Validate and persist each selected resource separately. Filter rows by
   filing date and form after decoding. Deduplicate identical appearances
   in the list while retaining every source reference. Flag inconsistent
   metadata for the same CIK and accession. Do not pick a winner by arrival
   order or discard one of two different accessions.
4. Materialize a deterministic item list. Group identical approved resource
   requests across jobs and avoid duplicates already verified locally.
   Reuse one response only where scope and freshness agree. A content
   digest saves storage after fetching. It cannot predict equality before
   a fetch. A missing primary URL consumes zero requests.
5. For a changing root, keep the old run tied to the original manifest.
   Start a new revision for changed descriptors and re-evaluate overlaps.
   Say exactly which manifest and resources were checked, over what time
   interval, and what the app did not check.

**Many issuers or a market-wide refresh.** Compare expected calls, bytes,
unpacking time, disk space and acceptable staleness with the SEC’s
[nightly bulk archives](https://www.sec.gov/search-filings/edgar-application-programming-interfaces).
The SEC describes approximate publication around 03:00 ET.
[Submissions](https://www.sec.gov/Archives/edgar/daily-index/bulkdata/submissions.zip)
covers filing histories and [Company Facts](https://www.sec.gov/Archives/edgar/daily-index/xbrl/companyfacts.zip)
covers structured XBRL data. These are large downloads. Neither is a ZIP of
all filing documents. An opt-in local archive import can serve many issuers
without each workstation contacting SEC. Record archive origin and date.
Validate entries and cap compressed as well as expanded bytes. Never
silently switch a small job to a market-wide transfer.

**Reconciliation.** [The SEC’s archive guide](https://www.sec.gov/search-filings/edgar-search-assistance/accessing-edgar-data)
describes public indexes from 1994 Q3 and alternate accession directories
after May 26, 2000. Availability varies. Subsequent-day removals can be
absent from earlier daily, feed and oldload indexes. Full and quarterly
indexes are rebuilt weekly, early Saturday, with post-acceptance changes.
Use the appropriate refreshed indexes to reconcile affected periods on an
approved schedule. A missing row on a rolling page, transient 404 or failed
download is not proof of withdrawal. Mark uncertain evidence for review.
On confirmed restriction suppress affected content and excerpts, update
indexes and exports under policy, and preserve a permitted minimal history.
Do not promise that already distributed copies can be recalled.

## Count the work before starting

For a frozen plan, count unique uncached requests. Keep estimated bytes
separate. One ZIP can cost more traffic than several small requests.

```text
planned starts = root checks + selected history files + facts calls
               + package or directory lookups + unique missing documents
actual starts  = all attempted requests including rechecks and retries
```

**Synthetic planning example.** Assume one root check, three selected history
files, 65 matching filings, two without a primary URL, and 40 distinct files
already verified. If the remaining URLs are unique, 23 primary requests
remain. Total **27 starts**, before retries. At 2 starts per second with no
burst the last start is at least 13 seconds after the first. That is a lower
bound, not an ETA. Rerunning fill against the same complete local inventory
needs zero starts. Rechecking the inventory is a different operation.

Show counts for each category. “65 filings, 63 primary documents saved,
2 no URL, 0 failed” is honest. “All 65 documents downloaded” is false.
Use **unknown**, **partial**, **complete for this manifest**, **stale**
and **restricted** as distinct concepts. Coverage and freshness are
independent. A complete older capture remains useful when a refresh fails.
Never replace its successful timestamp with the time of a failed attempt.

### Be a good SEC client

The [SEC developer guidance](https://www.sec.gov/about/developer-resources)
sets a ceiling of **10 requests per second per user across machines**.
It also asks clients to minimize demand. [Accessing EDGAR Data](https://www.sec.gov/search-filings/edgar-search-assistance/accessing-edgar-data)
gives the identification example. The following stricter settings are
proposals for this product.

* Use a truthful organization and monitored contact email in the User-Agent.
  Share one queue across metadata, archives, ticker lookups, retries, bulk
  downloads and foreground actions. Start with **2 starts/s**, at least
  500 ms apart without bursts, and at most two in flight. Back off further
  on pressure. Count starts even when the response fails.
* Across processes on one machine coordinate via a single owner or a
  shared scheduler. Across machines use an approved shared importer,
  coordinated per-user budget or centrally distributed archives. An
  independent limiter per laptop cannot guarantee the combined ceiling.
  Consider other tools and shared egress too. Do not work around blocks.
* Pause the shared queue on a rate restriction. The [SEC policy](https://www.sec.gov/privacy.htm)
  describes resumption after ten minutes below threshold. Conservatively
  stop for at least ten minutes, honor any longer
  [Retry-After](https://www.rfc-editor.org/rfc/rfc9110.html#section-10.2.3),
  persist the deadline across restarts and probe cautiously. Repeated
  restrictions require review. Stop on unexplained 403 or policy pages.
* Retry timeouts and transient 5xx responses only within the approved
  attempt and time budgets, for example two retries with increasing delay
  and jitter. Respect explicit server delays. Do not loop on malformed
  data, absent URLs or ordinary 4xx responses. A 200 containing the wrong
  payload is not a success. Restrict resource origins, disable unreviewed
  redirects and render saved content inertly.
* Verify available storage before work. Enforce streamed byte caps, cancel
  safely, retain completed items and report what is missing. Do not
  pretend that a post-download size check enforces a network budget.
  Enforceable limits must exist in the transport before enabling the mode.

## What the Haskell packages actually provide

I inspected the **0.1.1.0 source archives** of
[sec-edgar-api](https://hackage-content.haskell.org/package/sec-edgar-api-0.1.1.0/sec-edgar-api-0.1.1.0.tar.gz)
and [sec-edgar-client](https://hackage-content.haskell.org/package/sec-edgar-client-0.1.1.0/sec-edgar-client-0.1.1.0.tar.gz).
These findings are version-specific. Do not infer the available release
from an older tutorial referring to the 0.1.0.0 pair.

| Available now | Design implication |
| --- | --- |
| [API operations](https://github.com/black-belt-badger/sec-edgar-api/blob/22af7308978310b0f503f0007903ff2f02afed31/src/SEC/Edgar/Operations.hs#L139-L178) validate advertised names and expose `prepareSubmissionsIndex`, `indexFiles` and `prepareHistoricalFile`. `HistoricalFile` retains CIK and name only. | Run validated operations individually with `execute`. Expose validated optional date bounds before pruning by year. Until then process all advertised metadata files under the approved budget or report incomplete coverage. Filter documents locally. |
| [History traversal](https://github.com/black-belt-badger/sec-edgar-client/blob/5cb7be81bc737641a3906f00324fcc8fdfe84bd6/manual/filing-history.md) preserves order and overlaps, buffers results and fails at the first incomplete file. | Useful for a complete in-memory answer. A resumable job needs per-resource commits, coverage and a separate recovery policy. |
| [Public client](https://github.com/black-belt-badger/sec-edgar-client/blob/5cb7be81bc737641a3906f00324fcc8fdfe84bd6/src/SEC/Edgar/Client.hs) has per-client pacing of 125 ms between starts, one attempt, redirects disabled, and `readPrimaryDocument` with no GET when URL is absent. | Reuse the client. A 125 ms floor does not coordinate machines or implement the proposed 500 ms floor. Schedule individual attempts instead of wrapping a many-GET call in a single permit. |
| The normal decoded `execute` result does not expose the original successful metadata body and response headers. The [public filing](https://github.com/black-belt-badger/sec-edgar-api/blob/22af7308978310b0f503f0007903ff2f02afed31/src/SEC/Edgar.hs) has no reporting period. | Plan a bounded transport/response interface for validators, retry timing, exact evidence and streaming. Keep the existing decoder boundary. Do not invent report dates or assume every endpoint supports conditional requests. |

## Acceptance cases

Start with scripted responses and a virtual clock. No live SEC traffic
is required to establish these behaviors.

| Case | Expected observation |
| --- | --- |
| Browse, navigate, resize, open a local HTML document containing an external image, plan then cancel | Zero outbound requests. No auto-loaded resources. |
| Empty library, service unavailable | “Unknown locally”, no false zero. Approval of discovery is distinct from a query. |
| Previous year across New Year, inclusive source end equals January 1 | Freeze original dates. Include January 1, exclude next January 1. Do not skip the overlapping descriptor. |
| Adjacent files share a filing, an agent submitted it, two versions disagree | Retain both source observations. Flag conflict. No duplicate download for the same resource. |
| Root, file 1, then file 2 fails | File 1 remains local. Scope partial. Resume missing work against the validated manifest. |
| HTTP 429, restart and a second job | Shared cooldown survives. No job consumes an independent retry budget to bypass it. |
| File arrives after cancellation or lease replacement | Do not let a stale worker mark the job complete. Show retained work and remaining gaps. |
| Re-run a complete fill, then request reconciliation | First run sends zero GETs. Second shows explicit new checks. A corrected resource creates a new observation. |
| Disk fills, archive expands beyond budget or a response is malformed | No partial artifact promoted. Keep known-good versions and resumable failure detail. |
| Restore an old backup or replay events | No network calls. Reapply restrictions before allowing content to be searched or exported. |

Continue with [the library architecture and executable SQLite check](filing-library.md).
Measure how many keys a repeat task needs, whether readers can predict
network use, incorrect references, and the number of redundant requests.
