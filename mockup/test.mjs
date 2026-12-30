import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { displayLines } from '@black-belt-badger/tui-mockup-kit';
import { loadTestBundle } from '@black-belt-badger/tui-mockup-kit/testing';

const generated = process.env.EDGAR_GENERATED === '1';
const dir = new URL(generated ? '../docs/generated/' : '../docs/mockups/', import.meta.url);
const { start, press, project, screens, assertFrame, assertStudioSnapshot } =
  await loadTestBundle(new URL('bindings.json', dir));

const read = file => readFileSync(new URL('../docs/mockups/' + file, import.meta.url), 'utf8');
const traces = JSON.parse(read('traces.json'));
const rows = {
  amendment: ['1 of 4', '25-000018', 'amend-2025.htm', 'Amendment'],
  original: ['2 of 4', '25-000017', 'annual-2025.htm', 'Annual report'],
  current: ['3 of 4', '25-000016', 'unavailable', 'Current report'],
  prior: ['4 of 4', '24-000011', 'annual-2024.htm', 'Annual report'],
};
const sizes = [[40, 10], [80, 16], [132, 15]];

function checkView(s, selected, leaf, query) {
  const [count, serial, filename, formTitle] = rows[selected];
  const accession = '0000000099-' + serial;
  for (const [width, height] of sizes) {
    const { lines: grid } = assertFrame(s, width, height);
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
      if (width > 40) {
        const paired = leaf === 'amendment' || leaf === 'original';
        const title = width === 132 && paired
          ? formTitle + '   /   Period ended 2025-09-30'
          : count + '   /   ' + formTitle;
        assert.ok(text.includes(title), text);
      }
      assert.ok(text.includes(count) && /q (or|quit) +Esc quit/.test(text), text);
      assert.ok(grid.find(line => line.includes('Primary')).includes(filename), text);
      assert.ok(grid.find(line => /Accession +[0-9]/.test(line)).includes(accession), text);
      if (leaf === 'current') assert.doesNotMatch(text, /\.htm/);
    } else {
      assert.ok(text.includes(query + '│') && text.includes('Esc cancel'), text);
      assert.equal(text.includes('No exact match'), leaf === 'noMatch');
      const examples = 'Try 10-K, 10-K/A or 8-K.';
      const hint = width === 40 ? examples : examples + ' The list stays in filing order.';
      assert.equal(text.includes(hint), leaf === 'editing', text);
      assert.doesNotMatch(text, /quit/);
    }
  }
}

for (const [name, steps] of Object.entries(traces)) {
  test(name, async t => {
    const s = await start(t);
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

test('paste after a Find miss preserves the filing and respects the remaining space', async t => {
  const s = await start(t);
  for (const key of ['down', '/', 'q', 'enter']) await press(s, key);
  for (const c of '!κ\t\n') await press(s, c, { paste: true });
  assert.equal(s.activeStateIds().at(-1), 'noMatch');
  assert.deepEqual(s.snapshot(), { query: 'q', selected: 'original' });

  for (const c of '/ A-12345678901234567890') await press(s, c, { paste: true });
  assert.equal(s.activeStateIds().at(-1), 'editing');
  assert.deepEqual(s.snapshot(), { query: 'q/ A-123456789012345', selected: 'original' });
});

test('live projections reproduce the eight reviewed Studio snapshots', async t => {
  const s = await start(t);
  function compare(name) {
    const reference = screens.get(name);
    const { cols, rows } = reference.viewport;
    assertStudioSnapshot(project(s, cols, rows), name);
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
  const s = await start(t);
  await press(s, 'end');
  for (const c of '/123456789012345678901') await press(s, c);
  const query = '12345678901234567890';
  for (const [cols, height, expectedWidth] of [
    [39, 50, null], [132, 9, null], [40, 10, 40], [79, 24, 40],
    [80, 15, 40], [80, 16, 80], [131, 30, 80], [132, 15, 132], [240, 60, 132],
  ]) {
    const screen = project(s, cols, height);
    assert.equal(screen?.viewport.cols ?? null, expectedWidth);
    if (screen) assert.ok(displayLines(screen, true).join('\n').includes(query + '│'));
    assert.deepEqual(s.snapshot(), { selected: 'prior', query });
  }
});

// WCAG relative luminance of the authored sRGB pair, before terminal remapping.
function luminance(hex) {
  const values = hex.slice(1).match(/../g).map(c => parseInt(c, 16) / 255)
    .map(x => x <= 0.04045 ? x / 12.92 : ((x + 0.055) / 1.055) ** 2.4);
  return 0.2126 * values[0] + 0.7152 * values[1] + 0.0722 * values[2];
}

if (generated) test('Haskell board roles, rendered contrast and monochrome labels', async t => {
  const s = await start(t);
  assert.equal(screens.get('amendment').theme, 'tokyo-night');
  let lowest = Infinity;
  for (const key of ['', 'down', 'down', 'down', 'up', '/', 'q', 'enter']) {
    if (key) await press(s, key);
    for (const [width, height] of sizes) {
      const { screen, lines: grid } = assertFrame(s, width, height);
      const role = (label, color) => {
        const y = grid.findIndex(line => line.includes(label));
        assert.ok(y >= 0, label);
        assert.equal(screen.cells[y][grid[y].indexOf(label)].fg, color, label);
      };
      if (key === 'enter') role('No exact match', '#f7768e');
      if (key === 'up') role('unavailable', '#e0af68');
      if (key === 'q') role('q│', '#c0caf5');
      if (key === '') role('> ', '#7aa2f7');
      for (const cell of screen.cells.flat()) {
        if (!cell.char.trim()) continue;
        const a = luminance(cell.fg) + 0.05, b = luminance(cell.bg) + 0.05;
        const contrast = Math.max(a, b) / Math.min(a, b);
        assert.ok(contrast >= 4.5, JSON.stringify(cell));
        lowest = Math.min(lowest, contrast);
      }
    }
  }
  t.diagnostic('Lowest occupied-cell contrast ' + lowest.toFixed(2) + ':1');
});
