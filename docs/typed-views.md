# From a description of data to a family of views

**Follow-up.** [The Haskell experiment](haskell-ui-model.md) generates a
playable list and detail lookup, its behavior and a user guide. The tree,
graph and data-size policies below remain proposals.

**Design proposal · 30 December 2026 · [Issue #5](https://github.com/black-belt-badger/sec-edgar-brick-demo/issues/5)**

Suppose an analyst asks for one issuer’s filings. One hit deserves a readable
record. Four hits can fit beside a preview. Four thousand need fast movement,
a way to find a form and a stable return point. All three are answers to the
same question. Could Haskell describe the answer **once** and generate the
appropriate interface when the data arrives?

Two ideas work together here.

1. **Generate candidates from meaning.** A compact, typed vocabulary describes
   fields, identities, relationships and permitted actions. From it derive
   individual controls, groups, subviews, a detail page and collection views.
2. **Choose among them at run time.** Ordinary application code uses the task,
   actual data and available space to choose a presentation. The choice should
   be explainable, reproducible offline and overridable. No agent, code
   generation service or compilation step runs on the analyst’s machine.

This is for a later experiment. [The player](../README.md#play-the-mockup)
currently switches among three hand-authored layouts by terminal dimensions.
Its four rows never change. Keeping that baseline lets us measure whether a
generator earns its complexity.

## What should the author have to say?

Start with an example of the **intended authoring experience**. This is
pseudocode for one declaration, shared by a terminal and a GUI.

```text
collection Filings
  identity      accession      exact text, preserve punctuation
  order         filed desc, accession asc
  summary       form, filed, accession
  detail        summary + issuer + reportingDate + primaryDocument + provenance
  issuer        legalName + CIK (zero-padded identifier)
  reportingDate PeriodEnd | EventDate, each with a distinct label
  primaryDocument Available(filename) | Unavailable(reason)
  groups        issuer.CIK / formFamily / reportingYear (if meaningful)
  relations     amends(source, target, evidence) only when established
  actions       select(accession), find(form), cancel, quit
```

An interpreter can reuse the accession formatter in a row, a card, a tree
leaf and a graph node inspector. It can derive a labelled text field for
Find, read-only labels for identifiers and a missing-value explanation.
A GUI can offer a table and an inspector. A terminal can put that inspector
beside or below the list. Both should answer the same questions with the
same identity, units, ordering, validation and actions.

A generic record traversal can suggest fields. It cannot infer that an
identifier with leading zeroes is text, that a date denotes an event, or
that a filing supersedes another. In the [fixture](filing-field-test.md)
the two annual filings share a period. That supports a comparison labelled
“Same period”. Do **not** invent an amendment edge or summarize what changed.
For financial quantities add currency, scale, period and source before
offering formatting, sorting, aggregation or comparison.

## A small GADT sketch

A generalized algebraic data type lets each constructor constrain the types
of the value it consumes and the message it can produce. For instance a
read-only display can promise no user message, while a list selects by a
specific key type. The following self-contained example needs only `base`.
It sketches the vocabulary and an interpreter for a single cell. There is
no dependency on a widget library.

```haskell
{-# LANGUAGE GADTs #-}
module TypedViews where

import Data.List.NonEmpty (NonEmpty(..))
import Data.Void (Void)

data Field r a = Field String (r -> a) (a -> String)

data Column r where
  Column :: Field r a -> Column r

renderCell :: r -> Column r -> String
renderCell row (Column (Field label get format)) =
  label ++ " " ++ format (get row)

newtype Pick k = Pick k

data View model msg where
  Display :: Column r -> View r Void
  Input   :: String -> (String -> Either String a) -> View String a
  Group   :: NonEmpty (View s msg) -> View s msg
  At      :: (s -> r) -> View r msg -> View s msg
  MapMsg  :: (a -> msg) -> View s a -> View s msg
  List    :: Ord k => (r -> k) -> NonEmpty (Column r)
          -> View r Void -> View [r] (Pick k)
  Tree    :: Ord k => (r -> k) -> (r -> Maybe k)
          -> View r Void -> View [r] (Pick k)
  Graph   :: Ord k => (r -> k) -> (r -> [(String, k)])
          -> View r Void -> View [r] (Pick k)

newtype Accession = Accession String deriving (Eq, Ord)
newtype Cik = Cik String deriving (Eq, Ord)
data Issuer = Issuer { cik :: Cik }
data Filing = Filing { ref :: Accession, form :: String, issuer :: Issuer }

summary :: NonEmpty (Column Filing)
summary = Column (Field "Form" form id) :|
          [Column (Field "Accession" ref (\(Accession a) -> a))]

issuerCard :: View Issuer Void
issuerCard = Display (Column (Field "CIK" cik (\(Cik c) -> c)))

detail :: View Filing Void
detail = Group (fmap Display summary <> (At issuer issuerCard :| []))

-- Emit only the views for which the author supplied a relation.
data Collection r k = Collection
  { identify :: r -> k
  , columns :: NonEmpty (Column r)
  , inspectRow :: View r Void
  , parentOf :: Maybe (r -> Maybe k)
  , edgesOf :: Maybe (r -> [(String, k)])
  }

candidates :: Ord k => Collection r k -> NonEmpty (View [r] (Pick k))
candidates (Collection key cols card parent edges) =
  List key cols card :|
    (maybe [] (\p -> [Tree key p card]) parent ++
     maybe [] (\e -> [Graph key e card]) edges)

filings :: Collection Filing Accession
filings = Collection ref summary detail Nothing Nothing

data Page r = Page { draft :: String, results :: [r] }
data Action k a = Select (Pick k) | Find a

workspace :: (String -> Either String a) -> View [r] (Pick k)
          -> View (Page r) (Action k a)
workspace parse chosen = Group
  (At draft (MapMsg Find (Input "Find" parse)) :|
   [At results (MapMsg Select chosen)])
```

The author supplies `summary` once. `Column` hides the particular value type
so an accession and a form can sit in the same list. Pattern matching keeps
the projection and its formatter paired. `At` reuses a complete issuer
subview inside any model with a suitable projection. `Group` combines
children with the same message type. `MapMsg` lifts different child events
into a common sum type. The `workspace` function builds a page with a
search control and whichever collection view the policy chose.

Here `candidates filings` offers a list with a reusable detail view.
Providing only a validated parent function adds a tree. Providing edges
adds a graph. A relation with no edges for this particular answer can
still be a poor view, so the policy checks actual facts before choosing.
This split lets the author describe data once and lets different backends
offer the same logical actions.

Try changing `Collection ref summary` to `Collection (cik . issuer) summary`.
GHC rejects `Cik` where the collection promised `Accession`. A
plain text identifier would lose that check. `Input` describes a draft
parser. The interpreter retains the draft and error on `Left` and emits a
typed value on successful submission. The type alone cannot force an
interpreter to obey that protocol. Keep transitions and tests.

The example checks with GHC 9.10.3. To repeat from the repository root,

```sh
lab=$(mktemp -d)
sed -n '/^```haskell$/,/^```$/p' docs/typed-views.md | sed '1d;$d' > "$lab/TypedViews.hs"
stack exec ghc -- -Wall -Werror -fno-code "$lab/TypedViews.hs"
```

### From primitives to an entire screen

| Generated surface | Metadata or evidence required | Safe fallback |
| --- | --- | --- |
| Gadget or field | Domain, formatter, label, input parser and permitted command | Labelled read-only value |
| Detail and subviews | Field priority, grouping, projections, disclosure rules | Ordered labelled sections with full reference |
| Collection | Unique stable key, total order, column priorities and detail recipe | One card with position and next/previous |
| Tree | Valid parent relation or explicit grouping, stable sibling order | Flat list with group labels |
| Graph | Typed edges, endpoints, direction, labels, evidence and traversal order | Adjacency list plus selected-node detail |
| Whole workspace | Task, reachable actions, focus scopes, navigation history, available region | One active region with a visible way back |

The sketch’s tree describes a forest of rows of one type. To group issuers
and filings, construct a sum of group and leaf rows with disjoint keys,
then decide which rows are selectable. Reject duplicate keys, missing
parents and parent cycles before building a tree. A multi-parent relation
may be a graph. Check endpoints, allow legitimate cycles, track visited
nodes and bound expansion. Use a deterministic neighbor order. A diagram
is optional even in a GUI. In a terminal, “this filing → related records”
with a labelled edge list can be more usable than drawing a network.

## A deterministic choice when the answer arrives

Keep the decision pure. As a starting signature use
`choose task facts region previous override -> (plan, reason)`.
Facts include completeness, cardinality, measured widths, row heights and
validated relations. The region belongs to the view after chrome and
siblings have taken their space. Measure terminal cells or GUI font metrics
in the relevant backend. Never measure a filename in UTF-8 bytes.

For **finding one filing**, try the following ordered policy. These are
hypotheses to test, including the two-row margin.

1. Distinguish loading, error, *complete empty* and *partial page*. With an
   unknown total, offer navigation and say how many rows are loaded.
2. Honor an explicit feasible view choice. A pinned comparison needs both
   references visible. If it cannot fit, keep the pin and say why it is
   collapsed. Restore it when feasible.
3. For one confirmed result, offer its detail directly, keeping Find and
   Back. With more results compute `k`, the number of rows that fit with
   their full references after reserving the prompt, headings and preview.
4. For a complete result of 2 through `k` rows, show all of them. For
   `k + 1` or more, provide a scrolling window, position and jump controls.
   A narrow region can show one card at a time even for a long collection.
   Fetch or render only the necessary window for large results.
5. On a wide screen spend spare columns on a relevant comparison or
   more useful fields. Enter a tree or graph for a relationship task with
   supporting data or by explicit request. Row count alone never implies a
   hierarchy.

For example, with 12 usable one-line rows, 12 complete results fit and 13
require scrolling. On a live feed, switch back only once 10 fit or on an
explicit refresh. Record the previous plan to make that decision repeatable.
Defer discretionary changes while editing. If space disappears, immediately
use a viable layout with the same draft, error and cursor. A user should
never have to chase a moving action target.

**Invariant across plans.** Store selected accession, scroll anchor, query,
input owner, expansion keys, pins and return path independently of the
widgets. Reordering must preserve the accession. If it vanishes, say so,
clear stale details and require a fresh selection before acting on another
filing. Keep failure, unknown and unavailable distinct. Use the same key
meanings in every plan for a given input mode.

## How to try it later

1. Keep the four-row mockup as the control. Write one typed declaration,
   a validator and a pure choice function. Produce a text plan with a
   reason such as “13 results exceed 12 visible rows”. Start with list
   and detail only.
2. Interpret a finite sample into reviewable Studio layouts and expectations
   for [the same event traces](mockups/traces.json). Keep independent
   hand-written answers to catch a shared generator bug. Keep SCXML as the
   behavior example. Generate key hints from the allowed actions for each
   state and check them against the chart.
3. Try a Brick interpreter for the plan, then a second backend. Use stable
   names for focus, caches and viewports. External YAML or discovered data
   must be decoded and validated against a closed vocabulary of approved
   fields and actions. GADTs help *after* validation. Never evaluate data
   as a formatter, query or command.
4. Exercise 0, 1, `k − 1`, `k`, `k + 1`, very large and unknown totals.
   Cross them with narrow and wide regions, insertion, deletion, duplicate
   IDs, cyclic edges, long names and resize during an invalid draft. Assert
   identity, reachability, deterministic ordering, bounded work and no
   focus change from a passive update.
5. Compare against the fixed design using the [field test](filing-field-test.md).
   Record wrong references, extra keys, time to recover and unexpected
   switches. Retain the simpler policy if adaptation increases errors.

## Research trail

* [GHC 9.10.3 on GADTs](https://downloads.haskell.org/ghc/9.10.3/docs/users_guide/exts/gadt.html)
  explains type refinement during pattern matching.
  [Brick’s FormFieldState](https://github.com/jtdaugherty/brick/blob/2.9/src/Brick/Forms.hs#L184-L212)
  already packages fields with different internal state types in one form.
* [Generic Graphical User Interfaces in Clean](https://wiki.clean.cs.ru.nl/download/papers/2003/achp2003-GenericGUI.pdf)
  explores deriving editors from data types. The extra domain annotations
  above address what cannot be learned from structure alone.
* [SUPPLE](https://kgajos.seas.harvard.edu/papers/gajos10supple-aij.pdf)
  studies interface generation under constraints and user-specific costs.
  A short ordered decision table is an inexpensive first experiment here.
* The [W3C Abstract User Interface Model](https://www.w3.org/TR/abstract-ui/)
  separates interaction intent from concrete presentation. The
  [Brick study](brick-and-the-mockup.md) identifies which parts a terminal
  interpreter could reuse today.
