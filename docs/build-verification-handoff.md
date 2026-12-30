# Build and verification handoff to Common tooling

**Decision · 30 December 2026.** Give Common tooling the file-generation runner and the source-distribution reproducibility check. Each demo supplies its generator, output inventory and behavioral expectations. The shared player and its contract tests belong to `tui-mockup-kit`. The two existing tooling issues cover the proposed work. [Generation #48](https://github.com/black-belt-badger/haskell-verification-tools/issues/48) · [Source distributions #49](https://github.com/black-belt-badger/haskell-verification-tools/issues/49)

The [launcher follow-up](binding-manifest.md#ownership-of-setup-and-terminal-playback) records the subsequent move of setup and cross-demo staging into the kit and the distribution of its standalone `play` entry point.

## What is duplicated today

Compared the checked-in build, CI and mockup scripts at [SEC/EDGAR aa41e0a](https://github.com/black-belt-badger/sec-edgar-brick-demo/tree/aa41e0a92d44d6187ab123a3e4d30a9f91596cdc) and [Ollama 7e3d66b](https://github.com/black-belt-badger/ollama-brick-demo/tree/7e3d66bcd88ab12fafa63d6726903496030d7d8d).

| Current entry point | Evidence in the two repos | Proposed owner |
| --- | --- | --- |
| `make build` | Both 9-line Makefiles compile, create a temporary directory, run the generator, check four paths, copy them and clean up. Only executable and artifact names differ. | #48 handles staging, inventory and installation. The demo retains its build entry point and Stack package configuration. |
| `ci/verify.sh` | Both 24-line scripts are identical after substituting the executable and expected title. They snapshot the reviewed directory, run the updating build, diff it, exercise the starter and run `stack sdist`. | #48 supplies read-only drift checking. #49 verifies the resulting archive. Each demo retains the starter's help, error text and exit assertions. |
| `design/check.sh` | Both compile the generator with warnings as errors, compare all four files and regenerate in a private copy after editing Haskell. | Reuse #48 for the baseline comparison. The kit runs the shared rebinding check. Each demo supplies its source edits, expected screens, key trace and compiler diagnostics. Pass an explicit generator invocation when testing modified sources. |
| GitHub Actions | The 23-line workflows are byte-identical. They run the CI script and check the Cabal file and Stack lock for drift. Terminal and mutation checks have separate entry points. | Demo CI calls the delivered tools and keeps its triggers, Stack setup and metadata checks. |
| `mockup/setup.sh`, `play`, `mockup/check-shared.sh` | All three files are byte-identical. They install pinned playback dependencies, launch the player or stage the other demo's bundle and drive its tmux test. | This is player integration. The kit owns reusable playback behavior. Each demo owns its invocation and scenario assertions. |
| npm and terminal tests | Both run the kit's contract tests on their bundle. SEC also runs its hand-authored control. The tmux tests differ in keys, visible evidence and outcomes. | The kit maintains contract expectations. EDGAR owns Find, filing identity and history. Ollama owns routes, costs and the three endings. |

## What the two design checks share

Both `design/check.sh` scripts run a generator against reviewed output, change one Haskell binding in a private copy, then exercise the regenerated bundle. The kit's `assertKeyRebinding` checks the old and new wording on selected Studio screens and in the guide, presses the declared keys, checks the active SCXML leaf after each key, and returns the final chart data. [Kit testing API](https://github.com/black-belt-badger/tui-mockup-kit/blob/3ef29ce22acf6d35a020efa37a320236b1d5c146/README.md#checking-a-regenerated-key-binding)

| Demo | Expectations owned by the demo |
| --- | --- |
| SEC/EDGAR | Six Browse layouts replace `/ find form` with `? find form`. From the amendment, `/` leaves Browse in place, `?` opens Find, and a subsequent `/` sets the query to a literal slash. The wrong-mode Quit and unreviewed filing field must still fail generation for the expected reasons. |
| Ollama | Nine Pause layouts replace `x drop` with `z drop`. On the daemon route, `x` leaves Pause in place and `z` reaches Incomplete. The replay generator must reject a duplicate shortcut and Reset during Review. |

The initial four-file comparison is the adoption point for #48. A deliberately rebound bundle differs from the reviewed baseline by design. Its expected key behavior comes from the demo. #49 starts from the original members of an actual Stack source archive and compares them with fresh output from its packaged sources. Both tooling issues are open.

## Consumer inputs for both issues

Both generators accept one output-directory argument. The working directory for Stack is the package root. The destination for reviewed files is `docs/generated/`.

| Consumer | Executable | Declared generated files | Reviewed neighbor to preserve |
| --- | --- | --- | --- |
| SEC/EDGAR | `sec-edgar-brick-demo-generate` | `filings.tui.yaml`, `filings.scxml`, `guide.md`, `bindings.json` | `no-match.png` |
| Ollama | `ollama-brick-demo-generate` | `chat.tui.yaml`, `chat.scxml`, `guide.md`, `bindings.json` | `pause.png` |

Keep one generation inventory per demo for update, check and archive verification. The existing Cabal source list also includes human-authored files and illustrations. The manifest describes interactive behavior and is itself one of the outputs.

## #48 — verify and install generated files

The executable, argument vector, working directory, destination and declared paths form the consumer contract. Run each invocation into a fresh empty directory. Compare the entire staged output against the inventory, then compare the four declared files with their destination bytes. An unexpected fifth staged file and an unrelated PNG already at the destination have different meanings. A retired output in a mixed destination needs an explicit removal or prior ownership record.

* **Check mode** reports missing, unexpected and changed paths, exits unsuccessfully on drift, and preserves both the reviewed files and unrelated neighbors.
* **Update mode** installs only declared files after successful generation and complete inventory validation. A failing generator that has already written two files must leave the reviewed bundle intact.
* **Acceptance fixture** includes a path with spaces, missing output, unexpected output, a changed byte, partial generator failure and two successive deterministic runs. Seed a reviewed PNG and compare its bytes after both modes. Keep these tests runnable with a tiny Haskell generator and a provisioned offline toolchain.

## #49 — verify what actually shipped

The input is the particular Stack-produced source archive and the same consumer declaration. Read the expected members before generation. A fresh generator could otherwise recreate a missing member and conceal a packaging error. Build the packaged generator in a private extraction with the packaged configuration and pinned dependencies, run it into a separate empty directory, and compare its output with the original archive members. Report the archive, member path and failure stage. This check needs a provisioned compiler and dependency cache for offline execution.

Reuse #48's inventory and generation checks. The existing `archive-inventory` package can compare member paths, bytes via digests and file types from a caller's observations. Archive reading, extraction and generator execution still require a caller. The existing archive-read verifier exercises a separate SEC archive-reader interface. [Archive inventory](https://github.com/black-belt-badger/haskell-verification-tools/blob/7ebeb751ad076ad1b4f5f07d3c7f2f8ae4135b60/archive-inventory/README.md) · [Archive read checks](https://github.com/black-belt-badger/haskell-verification-tools/blob/7ebeb751ad076ad1b4f5f07d3c7f2f8ae4135b60/archive-read-check/README.md)

Acceptance should include a good archive, one missing `bindings.json`, one with a changed guide, and a packaged generator that cannot build. Checking file membership alone would miss the changed guide. Running the checkout executable would miss a broken packaged generator.

## Observations and adoption

Using fresh extractions of the current demo source archives and the installed Stack toolchain, both packaged generators built and reproduced the four archived files exactly in a separate directory whose name contained a space. In each disposable extraction, adding a line to the reviewed guide made today's CI script fail, but the build rewrote the guide before reporting drift. Modifying the generator to write a fifth file made today's CI pass because the Makefile copied only the four named files. These observations establish the baseline for #48 and #49. Normal demo CI currently stops at creating the archive.

1. Common tooling delivers #48 with a landed SHA, green push CI, an offline Stack example, test results and limits. Both demos pin it and compare old and new results. Preserve `make build` as the updating entry point and use check mode in CI.
2. Common tooling delivers #49 against the same declaration. Each demo feeds its new `stack sdist` archive to the verifier, including a clean-extraction run and negative archive fixtures in the tooling tests.
3. Consumer adoption can remove the duplicated staging, copying and comparison steps once both demos pass. Each demo continues to run its own key-change, wrong-mode, playback and terminal checks.
