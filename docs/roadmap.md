# A free SEC walkthrough, in the right order

**Planning decision · 30 December 2026 · [Brick #8](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/8) · [SEC board](https://github.com/orgs/black-belt-badger/projects/14)**

The first demonstration should answer a question a reader can check in a
minute. **Which filing am I looking at, and can I open its primary document?**
Give them an open-source, offline example with a keyboard, a small synthetic
issuer and the public Haskell types. Keep the existing CLI and filing browser
usable throughout. This decision schedules no implementation or publication.

## What comes first

1. **Verify the released libraries.** Follow the existing
   [Software Factory pilot and four decisions](https://github.com/black-belt-badger/black-belt-badger/issues/66).
   Re-pin the selected artifacts before starting. The earlier
   [six-package snapshot](https://github.com/black-belt-badger/black-belt-badger/issues/66#issuecomment-8202986825)
   predates the final [SEC](https://github.com/black-belt-badger/sec-edgar-client/issues/45#issuecomment-8205409430)
   and [Ollama](https://github.com/black-belt-badger/ollama-api/issues/167#issuecomment-8205415019)
   decisions. Accepted designs alone do not establish coverage.
2. **Finish requirements and verification.** Apply each pass across API,
   Client and the applicable non-UI demo code before starting the next pass.
   Run Liquid Haskell under a pinned profile and catch a deliberately false
   refinement. Then add meaningful refinements, independently check behavior
   and failure witnesses with Quint, reconcile EARS requirements, and
   regenerate the consumer and maintainer views. Review gaps and the
   fresh-reader handoff. The standalone Brick projects are outside that pilot.
3. **Review the application boundaries before scheduling either the
   walkthrough or the extensions.** Trace one user promise to the released
   declaration, a failing example, a test and the corresponding help.
   Separate the project's requirements history from the user's saved
   evidence. Agree what is a command, a query, an event and a transient
   interaction, what SQLite owns and what a replay may do. This is our
   extra design checkpoint. It adds no UI work to the library pilot.
4. **Schedule [the standalone walkthrough](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/2)
   separately.** It can ship without any of the nine later issues below.
   Review the small example before authorizing a larger library or a product.

## The blog demonstration

Start on a synthetic issuer. Use **Down** to move from an amendment to the
next filing. Verify form, filing date and accession in the detail view. Use
**/8-k Enter** to find the filing whose primary document is missing. Display
**No primary URL supplied** and make zero requests. The distinction between
“absent” and “failed to load” is the useful part of the story. A present URL
can be inspected as text in this demonstration. It never opens a browser.

Record the key sequence, the narrow and wide layouts, a monochrome run and
the no-network witness. A first-time reader should reproduce it with no
account, sibling clone, local service or preloaded database. Keep setup
downloads distinct from the offline run. The [existing design player](../README.md#play-the-mockup)
is a rehearsal. The Haskell starter still only prints its introduction.

| Existing public surface | What the first example may honestly show |
| --- | --- |
| [API 0.1.1.0](https://hackage.haskell.org/package/sec-edgar-api-0.1.1.0) and its [operations](https://github.com/black-belt-badger/sec-edgar-api/blob/22af7308978310b0f503f0007903ff2f02afed31/src/SEC/Edgar/Operations.hs#L139-L178) | Decode synthetic submissions through the public boundary. The root has recent filings and may advertise older files. Inspect the selected filing's accession, form, filing date and optional primary URL. |
| [Client 0.1.1.0](https://hackage.haskell.org/package/sec-edgar-client-0.1.1.0) and its [history contract](https://github.com/black-belt-badger/sec-edgar-client/blob/5cb7be81bc737641a3906f00324fcc8fdfe84bd6/manual/filing-history.md) | Historical traversal **already exists**. It follows advertised files in order, preserves overlaps and fails on an incomplete traversal. A recorded example can illustrate that boundary. It promises neither document contents nor a resumable local archive. |
| [Primary document handling](https://github.com/black-belt-badger/sec-edgar-client/blob/5cb7be81bc737641a3906f00324fcc8fdfe84bd6/src/SEC/Edgar/Client.hs) | A missing URL permits no GET. A filename by itself does not prove a readable document. A prepared request is distinct from a completed fetch. |
| [Illustrative screen](mockups/README.md) | The mockup supplies extra dates. The released filing type does not establish a reporting period or an amendment pairing. Omit these claims from a release-backed view. Never infer them from adjacency, filing date or form alone. |

The free example requires no subscription, live refresh, bulk import, analytics
engine or external data provider. Keep BBB as the engineering home. A small
9rove attribution in About or the article credits is an option if approved.
Keep startup and the working screen clear. Any future 9rove product combining
EDGAR and Finnhub for analytics needs a separate user study and a review of
data rights, attribution, redistribution, costs and provenance. No Finnhub
integration, credentials, paywall or organization move belongs in this demo.

## Later · Historical data and reliable acquisition

GitHub milestones belong to repositories. These three matching milestones
form one unscheduled backlog on the SEC board. They separate library work
from consumer policy. Each issue carries its own examples and acceptance
criteria. Existing issues retain their original scope.

| Milestone | Work left to decide or implement | Why a user cares |
| --- | --- | --- |
| [API](https://github.com/black-belt-badger/sec-edgar-api/milestone/3) | [#68 · History file bounds](https://github.com/black-belt-badger/sec-edgar-api/issues/68) | Skip a file only with defensible date evidence. Missing bounds cannot mean “outside the year”. |
| API | [#69 · Reported dates](https://github.com/black-belt-badger/sec-edgar-api/issues/69) | Separate the filing date from a reporting period or event date. |
| API | [#65 · Legacy primary links](https://github.com/black-belt-badger/sec-edgar-api/issues/65) | Handle the misleading `0001.txt` case without manufacturing a URL. |
| API | [#66 · Extract by sequence](https://github.com/black-belt-badger/sec-edgar-api/issues/66) | Identify a component inside an already captured submission. |
| [Client](https://github.com/black-belt-badger/sec-edgar-client/milestone/1) | [#50 · Complete submission](https://github.com/black-belt-badger/sec-edgar-client/issues/50) | A missing primary filename need not mean the complete submission is unavailable. |
| Client | [#53 · Bounded response evidence](https://github.com/black-belt-badger/sec-edgar-client/issues/53) | Preserve evidence and retry metadata while enforcing transfer limits. |
| [Brick research](https://github.com/black-belt-badger/sec-edgar-brick-demo/milestone/1) | [#9 · Resumable issuer plan](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/9) | Preview CIK, filing years, request and byte budgets. Resume missing work under shared pacing. |
| Brick research | [#10 · Offline ZIP comparison](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/10) | Compare a broad import against targeted requests using the same scope and coverage measures. |
| Brick research | [#11 · Reconciliation](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/11) | Keep prior observations and show corrections, withdrawals and uncertainty separately. |

The [SEC's nightly archives](https://www.sec.gov/search-filings/edgar-application-programming-interfaces)
cover submissions metadata and company facts. They do not contain a full
library of exhibits. For a single issuer first consider its submissions
index and only the relevant advertised history. For repeated broad work
compare one bulk import with many individual requests. Respect the
[SEC's fair-access guidance](https://www.sec.gov/search-filings/edgar-search-assistance/accessing-edgar-data)
across processes and machines, including retries. A client's pacing alone
cannot enforce a per-user limit. Any later test starts with local fixtures.

## Where the design evidence lives

* [Keyboard ergonomics](filing-ergonomics.md) and [the field test](filing-field-test.md)
  define the tasks to time and the recovery cases to observe.
* [Mockup languages](mockup-languages.md), [Brick and its ecosystem](brick-and-the-mockup.md)
  and [the palette study](color-in-the-terminal.md) explain the presentation choices.
* [Typed views](typed-views.md) and [the Haskell experiment](haskell-ui-model.md)
  show how code can later generate presentation, behavior and user help.
* [The SQLite study](filing-library.md) and [issuer acquisition](issuer-downloads.md)
  cover the later archive. Reading stored evidence is a query. Requesting a
  refresh is a command, even when it makes zero calls. A committed observation
  is an event. Cursor movement is local UI state. Keep one SQLite authority
  until measurements justify a separate, rebuildable analytical store.
