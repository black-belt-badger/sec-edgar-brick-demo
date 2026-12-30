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
| GitHub Actions | The 23-line workflows are byte-identical. They run the CI script and check the Cabal file and Stack lock for drift. Terminal and mutation checks have separate entry points. | The demo owns its triggers and test policy. The proposed reusable workflow owns runner setup and executes the metadata check. See [GitHub Actions ownership](#github-actions-ownership). |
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

## Makefile and CI adoption points

The current Makefiles differ on lines 5–6 (generator and output names). The CI scripts differ on lines 9, 15, 16 and 22 (starter executable, title and usage). The two workflow files are byte-identical. These line numbers refer to the tested [SEC/EDGAR checkout](https://github.com/black-belt-badger/sec-edgar-brick-demo/tree/59396c440806c89f7bb32c01bd1dc7009e0c2148) and [Ollama checkout](https://github.com/black-belt-badger/ollama-brick-demo/tree/5c466f7b3d9c45c7b77daaec3a412bfd54379ed4).

| Location | Consumer integration when the tool lands |
| --- | --- |
| Makefile 3–9 | Keep `make build` and `stack build`. Replace the staging, validation and copy recipe on lines 4–9 with #48 update. From the package root the current generator argv is `["stack", "exec", "<package>-generate", "--", stage]`, with the stage path passed as one argument. Use the four paths in the inventory above. |
| CI 4–8 | Keep a scratch directory for the starter test. Compile with `stack build`, then invoke #48 check against `docs/generated`. This replaces the snapshot, updating build and diff. |
| CI 9–23 | Keep the local starter smoke test. From outside the checkout, no arguments and `--help` must succeed with identical stdout containing the demo title and usage. `--invalid` must fail, leave stdout empty and write the expected usage line to stderr. Each demo owns those strings. |
| CI 24 | Create the sdist in a fresh archive directory. Pass that exact archive and the same output declaration to #49. The workflow retains its Cabal and Stack lock drift check. |

### Replay the archive comparison

Run this Bash recipe at either package root. Set `pkg` to the corresponding package name. It uses the checked-in version `0.0.0.0`, Stack 3.11.1, GHC 9.10.3 and provisioned pinned dependencies. The reference directory contains bytes read directly from the archive before any build. The last diff also catches extra generated paths. The temporary directory is kept for inspection.

```bash
pkg=sec-edgar-brick-demo  # or ollama-brick-demo
scratch=$(mktemp -d)
set -euo pipefail
case "$pkg" in
  sec-edgar-brick-demo) stem=filings ;;
  ollama-brick-demo) stem=chat ;;
  *) exit 2 ;;
esac
files=("$stem.tui.yaml" "$stem.scxml" guide.md bindings.json)
mkdir -p "$scratch/archives" "$scratch/src" "$scratch/reference" "$scratch/fresh output"
stack sdist --tar-dir "$scratch/archives"
root="$pkg-0.0.0.0"
archive="$scratch/archives/$root.tar.gz"
for file in "${files[@]}"; do
  tar -xOzf "$archive" "$root/docs/generated/$file" > "$scratch/reference/$file"
done
tar -xzf "$archive" -C "$scratch/src"
(
  cd "$scratch/src/$root"
  stack build "$pkg:exe:$pkg-generate"
  "$(stack path --local-install-root)/bin/$pkg-generate" "$scratch/fresh output"
)
diff -ru "$scratch/reference" "$scratch/fresh output"
```

### Acceptance cases exercised on both consumers

| Case | Result observed with today's entry points | Required tooling result |
| --- | --- | --- |
| Append a line to the reviewed guide in a disposable checkout, then run CI | CI reported drift after rewriting the guide. | #48 check fails, names `guide.md`, and preserves every destination byte. |
| Make the generator write a fifth file before writing `bindings.json` | CI passed and the Makefile discarded the fifth file. | #48 check and update fail on the extra staged path. |
| Make the generator exit unsuccessfully after writing the first three files | `make build` failed and all destination bytes, including the PNG, survived. | #48 update preserves this behavior. |
| Build a good source archive in a fresh extraction | Both packaged generators reproduced the four original members byte-for-byte, including when the staging path contained spaces. | #49 succeeds using the archive's own generator. |
| Omit `docs/generated/bindings.json`, change archived `guide.md`, or break packaged `design/Generate.hs` in three separate copies | Direct member lookup failed, guide bytes differed, and the clean extracted build failed, respectively. | #49 exits nonzero and identifies the failing stage and member or source file. |

These are consumer observations using the existing Make, Stack and archive commands. Common tooling should run its own positive and negative fixtures with network access disabled before handoff.

## Adoption

1. Common tooling delivers #48 with a landed SHA, green push CI, an offline Stack example, test results and limits. Both demos pin it and compare old and new results. Preserve `make build` as the updating entry point and use check mode in CI.
2. Common tooling delivers #49 against the same declaration. Each demo feeds its new `stack sdist` archive to the verifier, including a clean-extraction run and negative archive fixtures in the tooling tests.
3. Consumer adoption can remove the duplicated staging, copying and comparison steps once both demos pass. Each demo continues to run its own key-change, wrong-mode, playback and terminal checks.

## GitHub Actions ownership

Keep a caller workflow in each demo. Give Common tooling the single Stack verification job through `workflow_call`. Both 23-line files have the same bytes. An upgrade to the runner or setup action can then be reviewed once upstream, and each demo can adopt it by changing one commit pin. The job already has a stable interface in both repositories: run `bash ci/verify.sh` from the package root, then check tracked build metadata for drift. [SEC/EDGAR workflow](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/e3a04cc4d64475a8dddb9be0e2a992e291c119bc/.github/workflows/ci.yml) · [Ollama workflow](https://github.com/black-belt-badger/ollama-brick-demo/blob/1dee9959528b27f7e50ebac04ede0698e6272fff/.github/workflows/ci.yml) · [Common tooling proposal #51](https://github.com/black-belt-badger/haskell-verification-tools/issues/51)

| Owner | Decision or operation |
| --- | --- |
| Demo caller | Workflow name `CI`, caller job ID `offline`, all current `pull_request` triggers, pushes to `main`, and the `contents: read` permission ceiling. Pin the called workflow by its full landed commit SHA. Pass GHC and Stack versions as strings matching this demo’s `stack.yaml`. Each demo owns its required-check settings and the choice to upgrade. |
| Common tooling job | Ubuntu 24.04, 15-minute timeout, full-SHA checkout and Haskell setup actions, `persist-credentials: false`, Stack enabled and Cabal index update disabled. Run the fixed local script, then `git diff --exit-code -- '*.cabal' stack.yaml.lock`. Preserve the existing failure behavior. The call requires no secrets. |
| Demo verification | `ci/verify.sh` owns the build entry point, starter CLI expectations and source archive invocation. Each demo owns its generator, output inventory and decision to schedule its design, npm or tmux suites. Today those suites have separate entry points. |

**Proposed caller shape.** Replace the SHA placeholder only after Common tooling publishes the workflow. The proposed file path and two string inputs are the interface for #51.

```yaml
name: CI
on:
  pull_request:
  push:
    branches: [main]
permissions:
  contents: read
jobs:
  offline:
    uses: black-belt-badger/haskell-verification-tools/.github/workflows/stack-verify.yml@<full-landed-commit-sha>
    with:
      ghc-version: '9.10.3'
      stack-version: '3.11.1'
```

GitHub calls a reusable workflow at the job level. Its checkout defaults to the caller’s repository, so the script and package metadata come from the demo under test. The called job can retain or reduce the caller’s token permissions. The fixed script path gives the two callers the same interface without passing shell commands or inherited secrets. [GitHub workflow reuse](https://docs.github.com/en/actions/concepts/workflows-and-actions/reusing-workflow-configurations) · [Supported caller keywords and permissions](https://docs.github.com/en/actions/reference/workflows-and-actions/reusing-workflow-configurations)

**Adoption evidence.** The current successful main runs each report a job named `offline`. On 30 December 2026 both demo repositories and Common tooling were public, both demos allowed Actions, and GitHub reported no active rules or required status checks on either demo’s `main`. On a pilot PR, record the check name GitHub actually emits for the nested job and compare it with the branch settings at adoption time. Exercise a successful caller, a failing local script, and tracked Cabal or lockfile drift. Record the PR and landed push runs with the workflow SHA, then adopt that SHA in the second demo. Reverting the caller change restores the existing job. [SEC/EDGAR baseline run](https://github.com/black-belt-badger/sec-edgar-brick-demo/actions/runs/52615231948) · [Ollama baseline run](https://github.com/black-belt-badger/ollama-brick-demo/actions/runs/52615209621)

#51 can run the current verification scripts independently of the generator runner and archive verifier. When #48 and #49 land, each demo can adopt their commands inside its own script while keeping the same caller interface. [Generator runner #48](https://github.com/black-belt-badger/haskell-verification-tools/issues/48) · [Source archives #49](https://github.com/black-belt-badger/haskell-verification-tools/issues/49)

## Package and Stack ownership

Keep each demo’s Hpack package description, Stack project and generated lockfile in its repository. A shared YAML template would save a few component settings while adding another input to reproduce a standalone source archive. The two demos can upgrade the kit independently. This comparison uses [SEC/EDGAR 25124b4](https://github.com/black-belt-badger/sec-edgar-brick-demo/tree/25124b45c1ed016c995a00c4cf1a191831b54c68) and [Ollama 043de7c](https://github.com/black-belt-badger/ollama-brick-demo/tree/043de7c24b25dc951520a4ba7213f55e9afe615d).

| Declaration | What matches | What the consumer owns |
| --- | --- | --- |
| Hpack package metadata | Version `0.0.0.0`, MIT license, author, maintainer, Education category and `tested-with: GHC == 9.10.3`. | Package name, repository, synopsis, description and release decisions. Today’s matching metadata can evolve independently. |
| Hpack executable stanzas | After substituting the names, both component definitions match. The starter builds `app/Main.hs` against `base >= 4.20 && < 4.21`. The generator builds `design/Generate.hs` and also requires `tui-mockup-kit == 0.1.2.0`. Both use `-Wall -Wcompat`. | Executable names and dependency boundaries. The starter stays usable with just `base`. |
| Hpack `extra-source-files` | 23 literal paths in common. | SEC/EDGAR lists 56 entries, including its field-policy model, filing traces and research. Ollama lists 36, including its replay notes and screenshots of Review, Complete and Incomplete. The four generator outputs are only part of each archive. |
| Stack project | Both seven-line files are byte-identical: LTS 24.67, GHC 9.10.3, Stack 3.11.1, the package at `.` and one Git extra dependency for the kit. | Snapshot, compiler, supported Stack version and the reviewed dependency commit for that checkout. Each caller supplies the corresponding toolchain versions to CI. |
| Generated metadata | Both Stack locks currently resolve identical package and snapshot content. Both checked-in Cabal files identify Hpack as their generator. | Regenerate the local Cabal file from `package.yaml` and let Stack produce `stack.yaml.lock`. Review and commit both in the consuming repo. [Stack lockfile semantics](https://docs.haskellstack.org/en/stable/topics/lock_files/) |

### One additional tooling check

Within each checkout the kit’s Haskell package and its npm player must come from the same Git commit. Today both demos select `3ef29ce22acf6d35a020efa37a320236b1d5c146`. That commit provides Haskell version `0.1.2.0` and npm version `0.5.0`. The comparable values are the upstream repository and revision.

In a disposable clone of each demo we restored the previous npm manifest and matching lockfile at kit revision `0deeeaf97ef59f77166b5af741c8118294be55ed` while keeping the current Stack pair. With cached npm packages and the provisioned renderer, `npm ci --offline --ignore-scripts`, `bash ci/verify.sh` and the tracked Cabal/Stack-lock drift check all passed. Those checks exercised each dependency chain independently.

Common tooling #52 proposes a read-only offline check of the declared Stack Git dependency and npm tarball, including both locks. The demo supplies the repository identity, npm dependency name and paths. A mismatch should report both fields and revisions. The local CI script can adopt the check when delivered. #48 continues to own the four-output generation inventory, #49 verifies those members in the actual archive, and #51 provisions and invokes CI. [Cross-ecosystem revision check #52](https://github.com/black-belt-badger/haskell-verification-tools/issues/52) · [Generation #48](https://github.com/black-belt-badger/haskell-verification-tools/issues/48) · [Archive #49](https://github.com/black-belt-badger/haskell-verification-tools/issues/49) · [Workflow #51](https://github.com/black-belt-badger/haskell-verification-tools/issues/51)

## npm manifest and lockfile ownership

Keep both `mockup/package.json` and the npm-generated `mockup/package-lock.json` in each demo. Each pair describes an independently installable mockup and ships in that demo’s source distribution. A kit upgrade can land in one consumer before the other. Compared [SEC/EDGAR at 8e9a476](https://github.com/black-belt-badger/sec-edgar-brick-demo/tree/8e9a47611f3378ff1d0394df0b70d378399c33a8/mockup) and [Ollama at ba19183](https://github.com/black-belt-badger/ollama-brick-demo/tree/ba191831e40db6a5f1a54950aab7fe6650e241ed/mockup).

| Layer | What matches | What each demo owns |
| --- | --- | --- |
| Manifest | Private ES module package, Node `>=22.12`, the full-commit codeload URL for the kit, and `tui-studio: file:.studio`. Only `name` and `scripts.test` differ. | Its preview package name, supported runtime, direct dependency choices, kit upgrade and test entry point. |
| Test command | Both run the installed kit’s launcher and player contract checks, then local `node --test test.mjs`. | SEC/EDGAR checks both `docs/mockups` and `docs/generated` and runs its filing suite twice, setting `EDGAR_GENERATED=1` for the second run. Ollama checks the generated bundle and runs the replay suite once. The shared test implementations already live in the kit. |
| Lockfile | Both have lockfile version 3 and 72 package records including the root. All 71 non-root records match, including resolved URLs, integrity values, platform-specific entries and the Studio link. The only byte differences are the top-level `name` and `packages[""].name`. | Regenerate and commit the lock alongside that demo’s manifest. Equal dependency graphs today are compatible with separate upgrade schedules. |

**Scope of #52.** For `@black-belt-badger/tui-mockup-kit`, compare the codeload repository and full commit in three npm fields: the manifest dependency, its lockfile copy under `packages[""].dependencies`, and `packages["node_modules/@black-belt-badger/tui-mockup-kit"].resolved`. Compare those with the corresponding Git dependency and original/completed Stack lock entries in the same checkout. Both demos currently select `3ef29ce22acf6d35a020efa37a320236b1d5c146`. npm owns package resolution and integrity checks. The `file:.studio` link points to a different dependency: the kit’s setup script selects the upstream renderer revision and builds it with its own lockfile. [Common tooling #52](https://github.com/black-belt-badger/haskell-verification-tools/issues/52) · [Pinned renderer setup](https://github.com/black-belt-badger/tui-mockup-kit/blob/3ef29ce22acf6d35a020efa37a320236b1d5c146/cli/setup-studio.sh)

**Decision.** #52 covers the remaining cross-package-manager check as proposed. Keep the two lockfiles and test commands local. An additional Common tooling issue would duplicate work already assigned to npm, the kit or the demos.

**Verification.** In a fresh clone of each demo, with cached packages and a link to its provisioned renderer, `npm --prefix mockup ci --offline --ignore-scripts --no-fund --no-audit` and `npm --prefix mockup test` passed. SEC/EDGAR ran four contract checks per board and eight original plus nine generated filing tests. Ollama ran four contract and eleven replay tests. Both npm files in each clone matched their committed bytes after the install and test.

## Starter executable ownership

Keep each `app/Main.hs` in its demo. Both files are 22 lines. The four differing lines contain the usage string, title, walkthrough description and link to the current CLI. The shared code reads the argument list, selects an output stream and formats static text. The starter component depends only on `base`; the separate Haskell design generator already depends on `tui-mockup-kit`, and `./play` launches the interactive mockup. [SEC/EDGAR source](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/b41bd93f8eabcf02ff54b5c30ece8c2660c2537f/app/Main.hs) · [Ollama source](https://github.com/black-belt-badger/ollama-brick-demo/blob/cd0c2a6a8ebc7473cac066e6a5eaac5712a1fc94/app/Main.hs)

| Invocation | stdout | stderr | Exit |
| --- | --- | --- | --- |
| No arguments or exactly `--help` | Identical four-line overview ending in usage | Empty | 0 |
| Other argument lists | Empty | One usage line for that executable | 1 |

SEC/EDGAR owns the filing walkthrough and link to its filing browser and plain summary. Ollama owns the recorded-workflow introduction, interrupted-stream example and link to its workflow CLI. Each owns its command name, supported arguments and CLI smoke checks in `ci/verify.sh`.

A kit helper would take the demo’s text as input and wrap the existing three-case dispatch. That adds a library dependency to each starter for behavior unrelated to bundle generation or playback. Revisit extraction if both starters acquire a common operation such as loading and validating a bundle. That operation could live in the kit while the public command lines stay local.

Verified each compiled executable from an empty directory with no arguments, `--help`, `-h`, `--invalid`, a positional argument, `--help extra` and repeated `--help`. Exit codes and both output streams matched the table in all fourteen runs. The local CI scripts exercise the no-argument, help and invalid-option cases.

## Generator validation and artifact writing

Keep `design/Generate.hs` as each demo’s entry point. SEC/EDGAR has 69 lines and Ollama has 39. The common sequence reads one output-directory argument, validates the source model, then writes the board, chart, guide and bindings. Most of the validation expresses a different promise to each demo’s reader. [SEC/EDGAR generator](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/9d5a0f169ad9a91f8ac46df763499ef747e12384/design/Generate.hs) · [Ollama generator](https://github.com/black-belt-badger/ollama-brick-demo/blob/527682895c3dc508db097a5a8243cd7592222dc1/design/Generate.hs)

| Owner | Checks and decisions |
| --- | --- |
| SEC/EDGAR | Require 1–5 filing rows and enforce unique lowercase IDs, reserved-name exclusions and unique accessions. Compare the Haskell record’s field labels with the reviewed field list. The comparison pair must resolve to an annual filing and amendment for the same reporting date. Check allowed keys and unique display labels separately in Browse and Find. |
| Ollama | For every route/page scene, check unique event names and lowercase ASCII letter shortcuts. The prompt, reply prefix, final fragment and joined reply must each be nonempty, at most 38 characters and use the permitted printable ASCII subset. These limits belong to this authored fixture. |
| `tui-mockup-kit` | Own portable key spelling, format emitters and the manifest’s board/chart filename convention. The player preflights the emitted bundle, including unique physical keys per scene, valid event and payload mappings, chart leaf coverage, views and slots. A future Haskell-side preflight could check these same format rules on emitted scene specifications. |
| Common tooling #48 | Run a caller-supplied executable and argv in the package context with a fresh output stage. Require successful generation and the exact declared relative paths. Check mode reports missing, extra or changed files without writing to the destination. Update mode installs validated outputs and preserves reviewed neighbors such as screenshots. [Tooling contract](https://github.com/black-belt-badger/haskell-verification-tools/issues/48) |

Requiring each physical key to have a distinct event name would break filing Browse because both `/` and `q` send `char` with different payloads. The kit can reject two bindings for the same physical key while allowing multiple keys to send one event. The generators keep their stricter local policies and diagnostics. [Filing binding projection](https://github.com/black-belt-badger/sec-edgar-brick-demo/blob/9d5a0f169ad9a91f8ac46df763499ef747e12384/design/Bindings.hs) · [Player preflight](https://github.com/black-belt-badger/tui-mockup-kit/blob/3ef29ce22acf6d35a020efa37a320236b1d5c146/player/preview.mjs)

**Writing boundary.** Each demo supplies its four payloads and filenames: `filings.tui.yaml` and `filings.scxml`, or `chat.tui.yaml` and `chat.scxml`, with `guide.md` and `bindings.json` in both. Keep the four sequential writes to the supplied directory local for now. If filename drift becomes a problem, the kit is the place for a pure bundle description that derives sibling names from the stem. Staging and publication belong to #48 for any generator, including ones outside the TUI ecosystem.

**Observed behavior.** Both compiled generators rejected zero and two arguments. Each ran twice into separate directories with spaces, produced precisely the four reviewed files byte-for-byte, and named the emitted board and chart in its manifest. In a disposable stage, placing a directory at `guide.md` made each generator exit unsuccessfully after writing the board and chart, before writing the manifest. #48 should discard such a stage and keep the previous reviewed bundle intact.
