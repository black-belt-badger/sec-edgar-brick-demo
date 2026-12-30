// Exercise the installed Brick executable and the generated reference with the same keys.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { createBrickRunner } from '@black-belt-badger/tui-mockup-kit/testing/brick';

const root = new URL('../', import.meta.url);
const traces = JSON.parse(readFileSync(new URL('docs/mockups/traces.json', root)));
execFileSync('stack', ['exec', '--', 'bash', 'mockup/terminal-test.sh', '--suspend-runner', 'sec-edgar-brick-demo', '--browse'],
  { cwd: root, stdio: 'inherit' });

const runBrick = await createBrickRunner({
  root: fileURLToPath(root), executable: 'sec-edgar-brick-demo', args: ['--browse'],
});

async function compare({ session, referenceLines, waitFor, waitForExit }, width, step) {
  if (session.status === 'done') return waitForExit(0, step);
  const lines = referenceLines();
  const reference = lines.join('\n');
  const marked = lines.find(line => line.includes('> '));
  const accession = /\d{10}-\d{2}-\d{6}/;
  const selected = (marked?.match(accession) ?? reference.match(accession))[0];
  const editing = session.activeStateIds().includes('find');
  await waitFor(frame => {
    assert.match(frame, /CIK 0000000042/);
    assert.match(frame, /OFFLINE SAMPLE/);
    assert.ok(frame.includes(selected), frame);
    if (width >= 80) assert.ok(frame.split('\n').find(line => line.includes('> '))?.includes(selected), frame);
    if (editing) {
      assert.ok(frame.includes('Form  ' + session.snapshot().query + '│'), frame);
      assert.match(frame, /Esc cancel/);
      assert.equal(frame.includes('No exact match'), reference.includes('No exact match'), frame);
      assert.equal(frame.includes('Try 10-K, 10-K/A or 8-K.'), reference.includes('Try 10-K, 10-K/A or 8-K.'), frame);
    } else {
      assert.doesNotMatch(frame, /Esc cancel/);
      assert.match(frame, /Esc quit/);
      for (const label of ['Annual report', 'Amendment', 'Current report', 'Same period',
                           'The sample does not say what changed.']) {
        if (reference.includes(label)) assert.ok(frame.includes(label), frame);
      }
      for (const match of reference.matchAll(/Primary\s+(\S+\.htm|unavailable in this sample)/g))
        assert.ok(frame.includes(match[1]), frame);
    }
  }, step);
}

for (const [width, height] of [[40, 10], [80, 16], [132, 15]]) {
  for (const [name, steps] of Object.entries(traces)) {
    await runBrick(width, height, async test => {
      const { session } = test;
      assert.deepEqual(session.activeStateIds(), ['browse', 'amendment']);
      assert.deepEqual(session.snapshot(), { query: '', selected: 'amendment' });
      await compare(test, width, name);
      for (const [key, leaf, draft = ''] of steps) {
        await test.press(key);
        assert.equal(session.status === 'done' ? 'closed' : session.activeStateIds().at(-1), leaf);
        assert.equal(session.snapshot().query, draft);
        await compare(test, width, name + ' / ' + key);
      }
      console.log('PASS', width + '×' + height, name);
    });
  }
}

await runBrick(80, 16, async ({ waitFor, sendKey, paste, checkResizeRecovery, waitForExit }) => {
  await waitFor(frame => assert.match(frame, /Esc quit/), 'startup');
  paste('q/');                         // Browse ignores bracketed paste
  sendKey('tab');                      // Tab is unbound in Browse and Find
  sendKey('down');
  sendKey('/');
  sendKey('tab');
  sendKey('q');
  sendKey('enter');
  await waitFor(frame => assert.match(frame, /No exact match/), 'Find miss');
  paste('/ A-\x03\t\nκ!12345678901234567890');
  await waitFor(frame => {
    assert.match(frame, /Form  q\/ A-123456789012345│/);
    assert.match(frame, /0000000099-25-000017/);
    assert.doesNotMatch(frame, /No exact match/);
  }, 'paste edits the miss up to the field limit');
  sendKey('escape');
  sendKey('/');
  paste('8-!k');                       // Find accepts only form characters
  await waitFor(frame => assert.match(frame, /Form  8-k│/), 'filtered paste in Find');
  await checkResizeRecovery({
    keys: ['enter', 'backspace'], pasted: '10-K',
    checkRestored: () => waitFor(frame => {
      assert.match(frame, /0000000099-25-000017/);
      assert.match(frame, /Form  8-k│/);
      assert.match(frame, /Esc cancel/);
    }, 'compact Find restores the selected filing and draft'),
  });
  sendKey('enter');
  await waitFor(frame => assert.match(frame, /0000000099-25-000016/), 'resumed Find selects the 8-K');
  sendKey('/');
  sendKey('q');
  await waitFor(frame => assert.match(frame, /Form  q│/), 'q is draft text before interrupt');
  sendKey('ctrl+c');
  await waitForExit(130, 'Ctrl+C in Find');
  console.log('PASS bracketed paste, resize guard, draft preservation and Ctrl+C');
});
