// Run in a temporary directory with both generated charts and the pinned interpreter.
import { readFileSync } from 'node:fs';
import { strict as assert } from 'node:assert';
import { createSession } from '@tinyactors/scxmljs';

async function observe(chart, events) {
  const s = await createSession(chart);
  try {
    s.start();
    for (const event of events) {
      s.send(...event);
      await s.settled();
    }
    return [s.activeStateIds().at(-1), s.snapshot()];
  } finally { s.dispose(); }
}

const filings = readFileSync('sec-edgar/docs/generated/filings.scxml', 'utf8');
const type = [...'/8-k'].map(c => ['char', c]);
const submit = [...type, ['enter']];
assert.equal((await observe(filings, type))[1].query, '8-k');
assert.equal((await observe(filings, submit))[0], 'current');
const external = filings.replaceAll(' type="internal"', '');
assert.equal((await observe(external, type))[1].query, 'k');
assert.equal((await observe(external, submit))[0], 'noMatch');
const fallback = filings.match(/^ +<transition event="enter" type="internal" target="noMatch"\/>/m)[0];
const first = filings.replace(fallback, '').replace(/^( +<transition event="enter" cond=)/m, fallback + '\n$1');
const [leaf, data] = await observe(first, submit);
assert.equal(leaf, 'noMatch');
assert.equal(data.query, '8-k');
console.log('PASS observed query loss with external transitions and a shadowed match with fallback first');

const chat = readFileSync('ollama/docs/generated/chat.scxml', 'utf8');
const pause = [['enter'], ['enter']];
assert.equal((await observe(chat, [...pause, ['esc']]))[0], 'DaemonStopped');
assert.equal((await observe(chat, [...pause, ['escape']]))[0], 'DaemonPause');
assert.equal((await observe(chat, [...pause, ['letter_x']]))[0], 'DaemonIncomplete');
assert.equal((await observe(chat, [...pause, ['char', 'x']]))[0], 'DaemonPause');
console.log('PASS observed the pause persists when EDGAR event names reach the Ollama chart');
