// Exercise the installed Brick executable and the generated reference with the same keys.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { setTimeout as delay } from 'node:timers/promises';
import { fileURLToPath } from 'node:url';
import { loadPlayer, displayLines } from '@black-belt-badger/tui-mockup-kit';

const root = fileURLToPath(new URL('../', import.meta.url));
const traces = JSON.parse(readFileSync(join(root, 'docs/mockups/traces.json')));
const player = await loadPlayer(join(root, 'docs/generated/bindings.json'));
const install = execFileSync('stack', ['path', '--local-install-root'], { cwd: root, encoding: 'utf8' }).trim();
const exe = join(install, 'bin/sec-edgar-brick-demo');
const dir = mkdtempSync(join(tmpdir(), 'filing-brick-'));
const tmux = (...args) => execFileSync('tmux', ['-S', join(dir, 'socket'), '-f', '/dev/null', ...args], { encoding: 'utf8' });
const keys = { down: 'Down', up: 'Up', home: 'Home', end: 'End', enter: 'Enter', escape: 'Escape', backspace: 'BSpace' };

function start(width, height) {
  tmux('new-session', '-d', '-s', 'filings', '-x', String(width), '-y', String(height),
    'bash', '-c', 'before=$(stty -g); "$1" --browse; code=$?; test "$(stty -g)" = "$before" && echo "tty restored, exit $code"; sleep 30',
    'brick-test', exe);
}

async function waitFor(check, description) {
  let last;
  for (let i = 0; i < 80; i++) {
    const frame = tmux('capture-pane', '-p', '-t', 'filings');
    try { check(frame); return; } catch (e) { last = e; }
    await delay(25);
  }
  throw new Error(description, { cause: last });
}

async function compare(session, width, height, step) {
  if (session.status === 'done') {
    await waitFor(frame => assert.match(frame, /tty restored, exit 0/), step);
    return;
  }
  const lines = displayLines(player.project(session, width, height), true);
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

try {
  for (const [width, height] of [[40, 10], [80, 16], [132, 15]]) {
    for (const [name, steps] of Object.entries(traces)) {
      const session = await player.start();
      try {
        start(width, height);
        await compare(session, width, height, name);
        for (const [key, leaf, draft = ''] of steps) {
          if (key.length === 1) tmux('send-keys', '-t', 'filings', '-l', key);
          else tmux('send-keys', '-t', 'filings', keys[key]);
          await player.press(session, key);
          assert.equal(session.status === 'done' ? 'closed' : session.activeStateIds().at(-1), leaf);
          assert.equal(session.snapshot().query, draft);
          await compare(session, width, height, name + ' / ' + key);
        }
        console.log('PASS', width + '×' + height, name);
      } finally {
        session.dispose();
        tmux('kill-session', '-t', 'filings');
      }
    }
  }
  start(80, 16);
  try {
    await waitFor(frame => assert.match(frame, /Esc quit/), 'startup');
    tmux('set-buffer', 'q/');                         // Browse ignores bracketed paste
    tmux('paste-buffer', '-p', '-t', 'filings');
    tmux('send-keys', '-t', 'filings', 'Down', '/');
    tmux('set-buffer', '8-!k');                       // Find accepts only form characters
    tmux('paste-buffer', '-p', '-t', 'filings');
    await waitFor(frame => assert.match(frame, /Form  8-k│/), 'filtered paste in Find');
    tmux('resize-window', '-t', 'filings', '-x', '30', '-y', '8');
    await waitFor(frame => assert.match(frame, /Resize to 40x10/), 'resize guard');
    tmux('send-keys', '-t', 'filings', 'Enter');
    tmux('resize-window', '-t', 'filings', '-x', '40', '-y', '10');
    await waitFor(frame => {
      assert.match(frame, /0000000099-25-000017/);
      assert.match(frame, /Form  8-k│/);
    }, 'resize preserves the selected filing and draft');
    tmux('send-keys', '-t', 'filings', 'C-c');
    await waitFor(frame => assert.match(frame, /tty restored, exit 130/), 'Ctrl+C in Find');
    console.log('PASS bracketed paste, resize guard, draft preservation and Ctrl+C');
  } finally {
    tmux('kill-session', '-t', 'filings');
  }
} finally {
  rmSync(dir, { recursive: true, force: true });
}
