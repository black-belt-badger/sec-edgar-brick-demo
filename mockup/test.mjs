import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { compileDocument } from './.studio/dist/index.js';
import { start, press, project } from './preview.mjs';

const read = file => readFileSync(new URL('../docs/mockups/' + file, import.meta.url), 'utf8');
const traces = JSON.parse(read('traces.json'));
const screens = compileDocument(read('filings.tui.yaml')).screens;
const rows = {
  amendment: ['1 of 4', '25-000018', 'amend-2025.htm'],
  original: ['2 of 4', '25-000017', 'annual-2025.htm'],
  current: ['3 of 4', '25-000016', 'unavailable'],
  prior: ['4 of 4', '24-000011', 'annual-2024.htm'],
};
const sizes = [[40, 10], [80, 16], [132, 15]];
const lines = screen => screen.cells.map(row => row.map(c => c.char).join(''));

function checkView(s, selected, leaf, query) {
  const [count, serial, filename] = rows[selected];
  const accession = '0000000099-' + serial;
  for (const [width, height] of sizes) {
    const screen = project(s, width, height);
    assert.deepEqual(screen.viewport, { cols: width, rows: height });
    const grid = lines(screen);
    const text = grid.join('\n');
    for (const label of ['CIK 0000000042', 'OFFLINE SAMPLE', accession]) {
      assert.ok(text.includes(label), text);
    }
    if (width > 40) {
      const marked = grid.filter(line => line.includes('> '));
      assert.equal(marked.length, 1);
      assert.ok(marked[0].includes(accession), text);
    }
    if (leaf === selected) {
      assert.ok(text.includes(count) && text.includes('q or Esc quit'), text);
      assert.ok(grid.find(line => line.includes('Primary')).includes(filename), text);
      assert.ok(grid.find(line => /Accession +[0-9]/.test(line)).includes(accession), text);
      if (leaf === 'current') assert.doesNotMatch(text, /\.htm/);
    } else {
      assert.ok(text.includes(query + '│') && text.includes('Esc cancel'), text);
      assert.equal(text.includes('No exact match'), leaf === 'noMatch');
      assert.doesNotMatch(text, /quit/);
    }
  }
}

for (const [name, steps] of Object.entries(traces)) {
  test(name, async t => {
    const s = await start();
    t.after(() => s.dispose());
    let selected = 'amendment';
    checkView(s, selected, selected, '');
    for (const [key, leaf, query = ''] of steps) {
      await press(s, key);
      if (leaf === 'closed') {
        assert.equal(s.status, 'done');
        continue;
      }
      assert.equal(s.activeStateIds().at(-1), leaf);
      if (Object.hasOwn(rows, leaf)) selected = leaf;
      assert.deepEqual(s.snapshot(), { query, selected });
      checkView(s, selected, leaf, query);
    }
  });
}

test('live projections reproduce the eight reviewed Studio snapshots', async t => {
  const s = await start();
  t.after(() => s.dispose());
  function compare(name) {
    const reference = screens.find(screen => screen.name === name);
    const { cols, rows } = reference.viewport;
    assert.equal(project(s, cols, rows).ansi, reference.ansi);
  }
  compare('amendment');
  await press(s, 'down');
  for (const name of ['original', 'wide', 'compact']) compare(name);
  await press(s, '/');
  compare('editing');
  await press(s, 'q');
  await press(s, 'enter');
  compare('noMatch');
  await press(s, 'escape');
  await press(s, 'down');
  compare('current');
  await press(s, 'end');
  compare('prior');
});

test('layout boundaries never clip the selection or change the query', async t => {
  const s = await start();
  t.after(() => s.dispose());
  await press(s, 'end');
  for (const c of '/123456789012345678901') await press(s, c);
  const query = '12345678901234567890';
  for (const [cols, height, expectedWidth] of [
    [39, 50, null], [132, 9, null], [40, 10, 40], [79, 24, 40],
    [80, 15, 40], [80, 16, 80], [131, 30, 80], [132, 15, 132], [240, 60, 132],
  ]) {
    const screen = project(s, cols, height);
    assert.equal(screen?.viewport.cols ?? null, expectedWidth);
    if (screen) assert.ok(lines(screen).join('\n').includes(query + '│'));
    assert.deepEqual(s.snapshot(), { selected: 'prior', query });
  }
});
