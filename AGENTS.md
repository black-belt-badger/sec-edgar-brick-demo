# Working on the SEC EDGAR Brick demo

Start with the owning issue. Link a numbered branch through GitHub Development
before editing. Keep the walkthrough offline and synthetic. Preserve the existing
[sec-edgar-demo](https://github.com/black-belt-badger/sec-edgar-demo) interface in its own repository.

Run `bash ci/verify.sh` and check generated files with `git diff --exit-code -- sec-edgar-brick-demo.cabal stack.yaml.lock`.
Record the tested commit, commands, results and remaining gaps. Marek Dudek owns
scope, approval and release decisions. Keep UI work and publication parked until scheduled.

## Mockup ownership

Keep this demo's tasks, fixtures, Haskell design generator, generated bundle and domain acceptance tests here. Shared manifest types and playback code live in black-belt-badger/tui-mockup-kit. File reusable generation and verification tool requests in black-belt-badger/haskell-verification-tools. Use `make build` to compile the project and regenerate the four text files. Pin the same library commit in Stack and npm.
