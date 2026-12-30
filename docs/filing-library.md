# A filing library that can explain what it knows

**Design decision · 30 December 2026 · [Issue #7](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/7)**

A credit analyst opens a company reviewed last quarter. They need the
same source they quoted then, the filings observed since, and a clear
answer to “did we actually check?”. Those are three different questions.
A cache that overwrites yesterday’s response cannot answer the first.
A new download on every visit makes the second hard to reproduce. A
spinner followed by an empty list cannot answer the third.

**Recommendation.** Keep the analyst’s library in one local SQLite database.
Separate questions from requests for change. Preserve versions of source
evidence. Event-source the small part where a sequence of human decisions
matters. Make acquisition a durable, explicitly authorized job with bounded
effects. [The bulk plan](issuer-downloads.md) describes the sources,
network budget and recovery rules.

This is a proposal for a future app. The [playable design](haskell-ui-model.md)
remains a four-record, offline mockup. The [SQLite exercise](filing-library-check.mjs)
is a separate runnable check of a few claims below.

## Is reading SQLite a command?

**Usually it is a query.** Name the boundary and ask what the caller is
asking that system to do. A command expresses an intention to change
something or perform an effect. A query asks for an answer without changing
the application’s business state. Haskell `IO`, disk access, a button press
and the HTTP verb each answer different questions.

“Show me last year’s filings” can be a UI instruction, a local read and
a redraw. “Make last year available offline” is a durable application
command. It may require zero network calls if the library already covers
the request. Conversely a one-off remote lookup which promises no local
change is a query with an external effect to disclose. I would omit that
path initially so ordinary browsing always works offline.

| Intent or occurrence | Classification at the relevant boundary | Durable result and network behavior |
| --- | --- | --- |
| Down, resize, type `q` in Find | Input event → change to transient UI state | No business history. May trigger a local page query. |
| Draw labels, available shortcuts or the selected card | Pure rendering of state and a read model | No SQL or HTTP inside drawing. A separate query may supply the data. |
| List filings, load a saved finding, read a document, check coverage or job progress | Application query | Local SQLite only. A miss returns missing, incomplete or unknown. |
| Calculate a download plan from local coverage | Pure calculation over query results | No request, reservation or job. Unknown cost stays unknown. |
| Discover remote inventory **and keep the result** | Application command | Create an authorized discovery job. The worker’s SEC GET is a read at the provider boundary. |
| Fill missing documents, pause, cancel or resume | Commands to the job owner | Persist the decision. A complete library may satisfy a fill without contacting the SEC. |
| Fetch a resource already assigned to a worker | Execution of a permitted external effect | The response is input. Only after validation and commit can the app claim that it stored evidence. |
| Open a saved document and mark it reviewed | A query plus a distinct `MarkReviewed` command | The read can succeed while the write fails. Surface both outcomes. Prefer explicit review. |
| Save a search, pin a filing, revise a finding | Local commands | Durable writes with no SEC traffic. |
| Preview a workpaper / write it to a file | Query / export command | A file is an external effect even when the database is unchanged. Show destination and disclosure scope. |

The distinction follows [command–query separation](https://martinfowler.com/bliki/CommandQuerySeparation.html)
and [CQRS](https://martinfowler.com/bliki/CQRS.html). A read can produce
incidental diagnostics or an infrastructure cache entry. If the promise
includes saving evidence, recording a review or updating a durable
recent-items list, model that write explicitly. HTTP [safe methods](https://www.rfc-editor.org/rfc/rfc9110.html#section-9.2.1)
describe the requested operation on the server. They say little about
the client’s decision to retain a response.

### Expose both source and effect in the UI

A “LOCAL” label on the list can be true while a background worker sends
requests. Show *where these rows came from*, *what the next action will
do* and *what is happening globally*. Keep these visible in the compact
view too. These are proposed terminal fragments with fictional counts.

```text
EXAMPLE CO   0000000042   Filed 2025                   LOCAL · SQLite
3 filings    2 primary files saved    1 no URL          Checked 29 Dec 16:40 ET
> 10-K/A     2025-12-03   0000000099-25-000018
  10-K       2025-11-14   0000000099-25-000017
  8-K        2025-11-06   0000000099-25-000016
Enter read local   / find   d plan download   n save note     Network idle
```

```text
LOCAL · SQLite   Results through revision 42
SEC ACTIVE · Other issuer · 7/12 saved · p pause
```

“Offline” should be enforceable. Disable outbound work, including ticker
resolution, background refreshes, document subresources and update checks.
Before indicating that the network is off, cancel or drain in-flight work.
An external link must announce that it leaves the app. A cold library
says “No local history yet. Plan download.” A successful search over
complete local coverage can say “No matching filings in this scope.”
Neither path silently fetches data. Use [color as reinforcement](color-in-the-terminal.md)
with text and distinctive controls in every mode.

## Which history should we keep?

| Kind | Examples | Retention and use |
| --- | --- | --- |
| UI interaction | Keypress, focus change, scroll, resize | In memory. Opt-in short diagnostic traces with synthetic or redacted data. No default keystroke or query log. |
| Operational record | Attempt, HTTP status, failure category, byte count, next retry, lease | Bounded job and attempt history for recovery. Keep durable coverage and provenance after diagnostics expire. |
| Source observation | Response observed at a time, validated document version, conflicting metadata, corrected index | Retain approved immutable observations and artifacts as evidence. Source content is subject to withdrawal and retention policy. |
| Business fact | `FindingSaved`, `EvidenceAttached`, `FindingRevised`, `ReviewRecorded`, `FindingWithdrawn` | Ordered facts from which the current and historical findings can be reconstructed. |
| Notification | “Library advanced to revision 42”, progress tick, redraw | A prompt to re-query. Losing it must never lose a finding. |

A submitted command can be refused, accepted without a change, queued or
committed with one or more facts. “Download requested” records intention.
It does not prove that a file arrived. A transport success is also
insufficient if decoding, validation or the database commit failed.
A provider correction is an observation of an outside fact, independent
of a human editing a finding. A button click is a poor proxy for either.

If reopening the previous workspace is valuable, store a small checkpoint
of issuer, accession, filters and layout preference on explicit save or
clean exit. Restoring that checkpoint is a query plus UI initialization.
If policy requires an access record, make the audited access a distinct
operation and define whether it must fail closed when logging fails. A
diagnostic trace, a required access record and a financial finding have
different readers, privacy risks and retention periods.

**Event sourcing (ES)** is a claim about authority. If losing the current
finding table is recoverable from the ordered facts and referenced evidence,
we have event-sourced findings. Recording a history alongside authoritative
mutable rows is an audit trail. It can be a good choice for jobs, preferences
and technical diagnostics. Rebuilding an index from stored documents is a
projection rebuild even without ES. There is no reason to event-source
a progress bar or turn every HTTP byte into a domain event.

For a first read-only browser, start with ordinary durable observations
and job tables. Introduce the finding stream with the first feature that
needs a reviewable revision history. If all users need is a bookmark,
a row and a timestamp may suffice. A study of [19 event-sourced systems](https://arxiv.org/abs/2104.01146)
reports practical evolution and replay challenges. [Fowler’s account](https://martinfowler.com/eaaDev/EventSourcing.html)
also explains why replay must isolate external systems.

## One database, two models

The write model answers “may I accept this change at this version?”. The
read model answers “what can this person see for this issuer and interval?”.
Use separate Haskell interfaces and transactions in one process. The
[shared-store form of CQRS](https://learn.microsoft.com/en-us/azure/architecture/patterns/cqrs)
allows synchronous projections and immediate read-your-writes. A message
broker, network service and separate database add no value to this first
experiment.

```text
Key → transient UI state → typed intent
                           ├─ Local query → read-only connection → view → draw
                           ├─ Local command → short SQLite transaction → receipt
                           └─ Confirmed acquisition → durable job and scope
                                                        ↓
                                    paced worker → SEC → validate response
                                                        ↓
                                     short SQLite transaction → new revision
                                                        ↓
                                        notify UI → repeat local query
```

### What SQLite should own

Give each saved finding an ID, a claim in the analyst’s words, an author,
an effective date if relevant, and one or more evidence references. A
reference points at a specific artifact version and section, page, table
or fact context. Record which library revision was reviewed and the
coverage gaps the reader accepted. Export that manifest with the finding.
The next review can then explain both **what changed in the sources**
and **what changed in our interpretation**.

| Logical records | Key and minimum evidence | Authority |
| --- | --- | --- |
| Issuer, filing and issuer–filing association | Padded CIK text, complete accession text, source identity. Preserve original values and associations. | Derived current catalog over versioned observations. A filing agent can supply the accession prefix. |
| Observation, resource version and artifact | Resource, requested scope, URL, observed UTC, status, relevant validators if present, decoded byte count, digest and algorithm, media type, decoder version and content | Keep approved response bytes once per content digest, initially as bounded SQLite BLOBs. Multiple observations can point at one artifact. Retain the source independently of derived text. |
| Filing version, fact and source link | Filing date, form, reporting date **if known**, source artifact and locator. For XBRL also taxonomy, concept, unit, period, accession and context when available. | Distinguish observed source, extracted values and analyst interpretation. Preserve conflicting versions and extraction provenance. |
| Manifest, job, item and attempt | Frozen scope, origin and time, authorized request/byte bounds, item identity, status, lease, retry eligibility, error category and checkpoint | Operational authority. Keep failed items for resumption. A manifest and item outcomes justify coverage. |
| Finding, evidence and review stream | ID, stream version, event type and schema version, request identity, actor, time, causation, referenced evidence version and locator | Authority for user decisions. Preserve each version’s evidence link. A correction cannot silently retarget an old citation. |
| Receipts, projections and indexes | Request ID plus canonical intent, original result, current finding, filing list, coverage, full text and projection position | Receipts protect retries. Rebuild derived views from their authorities. Search is never the only copy of a document. |

Answer **as filed**, **as observed** and **as reviewed** separately. A
filing dated November 14, first obtained December 2 and cited December 4
was not in this library on November 15. Use the filing date for filing-year
filters, a recorded observation or commit position for “known by”, and
finding version for “what did we conclude?”. For “what changed since review?”
compare against the saved library revision. Include new, corrected and
withdrawn observations even when their filing dates precede that review.

### A safe commit and replay boundary

1. A local command carries a request ID, its canonical intent and expected
   stream version. In a short write transaction look up the receipt **before**
   checking the version. An identical retry gets the original outcome.
   Reject reuse with different intent. A stale new edit needs reconciliation.
2. Decide against authoritative state. Append accepted facts with contiguous
   stream versions, update the local view and save the receipt atomically.
   For a batch, give each fact a position and ordinal. Persist a pending
   effect or job in the same transaction when needed. Acknowledge only
   after commit. A command may return a receipt without becoming a lookup.
3. A worker claims a job item with an expiring lease and generation number.
   Release the writer before network I/O. Commit the validated artifact,
   observation, item result, coverage change and library revision together.
   Reject late results for superseded leases. A crash after a GET can
   require another GET. Promise idempotent local effects, never exactly-once
   delivery across HTTP and SQLite.
4. Replay reads verified, versioned facts in order. A gap, unknown schema
   or missing required artifact produces a visible error at that position.
   Do not silently skip, fetch, export, notify outsiders or repopulate the
   work queue. Historical reconstruction uses compatible decoders and
   retained local evidence. A permitted deletion may leave a citation whose
   original bytes are explicitly unavailable.
5. On restart, reveal interrupted jobs and their last committed progress.
   Default to paused after an unclean shutdown. Resume only under the
   agreed policy and current budget. Previously sent requests cannot be
   recalled. A cancellation stops new starts and preserves committed work.

This uses the [outbox principle](https://microservices.io/patterns/data/transactional-outbox.html)
for work that must survive a crash. A SQLite job table can serve as the
queue. A background consumer may deliver twice, so keep request IDs,
resource identity, evidence digests and filing accessions distinct.

### Local durability and privacy

* Use short transactions and one coordinated writer. SQLite allows
  [concurrent readers and one writer](https://www.sqlite.org/lang_transaction.html).
  Give the query interpreter a read-only connection and no network client.
  Enable [foreign keys](https://www.sqlite.org/foreignkeys.html) on each
  connection and verify the setting. Migrate schema under version control.
* Use a local disk. If enabling [WAL](https://www.sqlite.org/wal.html) for
  concurrent browsing, use a build with the documented WAL-reset fix,
  choose [synchronous FULL](https://www.sqlite.org/pragma.html#pragma_synchronous)
  for durable findings, monitor checkpoints and avoid long-lived readers.
  Never run a live shared database on a network drive or sync just the main
  file. Make consistent [online backups](https://www.sqlite.org/backup.html)
  and test restore, integrity, foreign keys, digests and replay.
* Set per-item, decompressed-size and total disk budgets. Stop before
  exhausting free space. Retain user findings and pinned sources by
  default. Distinguish regenerable extracts, disposable diagnostics and
  approved evidence. Offer a storage report and explicit retention choices.
* A list of monitored issuers and analyst notes can reveal strategy even
  when every filing is public. Restrict local access, protect backups,
  use managed disk encryption where required and keep telemetry off.
  Do not assume that a normal SQLite file is encrypted. Keep sensitive
  text outside irreversible event payloads when policy requires erasure.
  Apply withdrawals to search, display, exports and restore procedures.
  A local audit history is neither tamper-proof nor a regulatory archive.

## Where polyglot persistence fits

[Polyglot persistence](https://martinfowler.com/bliki/PolyglotPersistence.html)
means different storage technologies actively serving different workloads
in one system. An interface with interchangeable SQLite and PostgreSQL
implementations is backend portability. Several tables, separate read/write
models, or a full-text index inside SQLite still constitute one storage
technology here.

| Trigger to investigate | Additional store and responsibility | Recovery test |
| --- | --- | --- |
| Ordinary issuer browsing and local keyword search | Stay with SQLite and optionally [FTS5](https://www.sqlite.org/fts5.html). Maintain search entries when text changes or is withdrawn. | Drop and rebuild the index from retained text. Compare hits and exclusions. |
| Cross-issuer, multi-year analytical scans demonstrably interfere with interactive work | Evaluate an embedded [DuckDB](https://duckdb.org/why_duckdb) projection over approved observations. SQLite owns findings, artifacts and jobs. | Delete the analytical copy, rebuild offline, compare values, units and source IDs at the same revision. Simulate duplicate delivery and interruption. |
| Large primary files or exhibits make backup/restore budgets unworkable | Consider a content-addressed file store for immutable bytes. SQLite retains provenance, pins and references. | Stage and verify bytes before publishing a reference. Reconcile orphans, test manifest-consistent backup and restore, and surface missing files. |

Only the latter two add storage technologies. Introduce one at a time.
Benchmark the same issuer, full-text and portfolio queries on representative
data with cold and warm caches. Compare latency during import, disk use,
backup, rebuild time and operational complexity. Keep the second store
only if it resolves a measured problem worth its maintenance cost.

For an analytical projection, use a committed library-wide feed position
from the serialized writer. A finding’s stream version cannot order changes
to other findings. Apply changes and advance the target checkpoint in
one target transaction, or rebuild a new verified copy and switch it in.
Show “analysis through 40, library at 42”. For restricted evidence check
current access before serving even a stale projection. Revoke access
immediately. A lagging store cannot be a loophole.

## Fit with the typed UI proposal

Extend the [Haskell description](haskell-ui-model.md) with an inspectable
intent. This sketch names boundaries, not a new library or implemented API.

```haskell
data Query a where
  ListFilings :: Scope -> Query FilingPage
  Coverage    :: Scope -> Query CoverageReport
  ReadFinding :: FindingId -> Revision -> Query FindingView

data Command
  = SaveFinding Draft ExpectedVersion
  | RequestAcquisition ApprovedPlan
  | Pause JobId | Resume JobId | Cancel JobId

data Intent = Navigate Movement | Ask SomeQuery | Submit Command
```

A query interpreter gets a local reader. A command handler gets a writer.
Only the worker gets the SEC transport. Construct `ApprovedPlan` through
validation of a reviewed scope and finite budget. The UI can derive
“local read”, “local write” or “may contact SEC” from the operation,
then show actual job activity independently. A type tag is useful only
when the interpreter respects that capability boundary. Use SCXML for
focus, approval, cancellation and recovery examples. Keep the acquisition
rules in application code. A terminal closing must not erase job state.

## An executable check, and what remains unproven

Run `node docs/filing-library-check.mjs` with Node 24, independently of
the player. It uses [node:sqlite](https://nodejs.org/docs/latest-v24.x/api/sqlite.html)
and a temporary local database, then removes only its own scratch directory.
No network, package install or application database is involved.

With Node 24.22.3 and SQLite 3.54.1 the [four synthetic rows](filing-field-test.md)
returned three 2025 records, one absent filename and zero events. A write
through the reader failed. An interrupted write left neither a new event
nor a view change. A stale edit and a changed retry were rejected. Retrying
the original command after a revision returned its original receipt.
Replaying two facts recovered the first and then the latest evidence link.

This is a one-event-per-command teaching example. It injects an exception,
not power loss. It does not exercise production storage, real downloads,
permissions, multi-process scheduling, WAL failure, backups or a second
store. Test those separately. Start the next refinement with the offline
[bulk acceptance cases](issuer-downloads.md#acceptance-cases) before
connecting a live client.
