import { readFileSync } from 'node:fs';
import { createSession } from '@tinyactors/scxmljs';
import { compileScreen, parseSpecContent } from './.studio/dist/index.js';

export const generated = process.argv.includes('--generated') || process.env.EDGAR_GENERATED === '1';
const directory = generated ? 'generated' : 'mockups';
export const readDesign = name =>
  readFileSync(new URL('../docs/' + directory + '/' + name, import.meta.url), 'utf8');
const board = parseSpecContent(readDesign('filings.tui.yaml'));
const views = new Map(board.states.map(view => [view.name, view]));
const fits = (size, cols, rows) => cols >= size.cols && rows >= size.rows;

export async function start() {
  const session = await createSession(readDesign('filings.scxml'));
  session.start();
  return session;
}

// Each call processes one decoded event. Only the chart decides how to respond.
export async function press(session, key) {
  if (key.length === 1) session.send('char', key);
  else session.send(key);
  await session.settled();
}

function compact(selected, leaf, query) {
  const layout = structuredClone(views.get('compact').layout);
  const card = board.player.compact[selected];
  if (leaf === selected) {
    layout.content = card;
  } else {
    const field = structuredClone(board.player.compactFind);
    field.find(item => item.input).input.value = query;
    if (leaf === 'noMatch') field.find(item => item.id === 'hint').text = board.player.miss;
    // Keep issuer, position and accession as context while the field owns input.
    layout.content = [...card.filter(item => item.keepOnFind), { spacer: true }, ...field];
  }
  return layout;
}

const pane = (layout, id) => layout.children.find(child => child.id === id);
const listIn = node => node.content.find(item => item.list).list;

function full(selected, leaf, query, wide) {
  const browse = views.get(selected).layout;
  const { selected_index, items } = listIn(pane(browse, 'rows'));
  const normal = structuredClone(views.get(leaf).layout);
  const detail = pane(normal, 'detail');
  if (leaf !== selected) detail.content.find(item => item.input).input.value = query;
  if (!wide) {
    listIn(pane(normal, 'rows')).selected_index = selected_index;
    return normal;
  }

  const layout = structuredClone(views.get('wide').layout);
  const split = pane(layout, 'split');
  const results = pane(split, 'results');
  results.title = ' Filings   /   ' + (selected_index + 1) + ' of ' + items.length + ' ';
  listIn(results).selected_index = selected_index;
  const comparison = pane(split, 'comparison');
  const comparisons = board.player.comparisons ?? {
    amendment: board.player.amendmentComparison, original: {},
  };
  if (Object.hasOwn(comparisons, leaf)) Object.assign(comparison, comparisons[leaf]);
  else {
    comparison.title = detail.title;
    comparison.content = detail.content;
  }
  Object.assign(pane(layout, 'keys'), pane(normal, 'keys'));
  return layout;
}

const small = views.get('compact').viewport;
export const fitsPreview = (cols, rows) => fits(small, cols, rows);

export function displayLines(screen, mono) {
  return mono ? screen.cells.map(row => row.map(cell => cell.char).join(''))
              : screen.ansi.split('\n');
}

export function project(session, cols, rows) {
  const leaf = session.activeStateIds().at(-1);
  const { selected, query } = session.snapshot();
  const wide = views.get('wide').viewport;

  if (!fitsPreview(cols, rows)) return null;
  const size = fits(wide, cols, rows) ? wide : fits(board.viewport, cols, rows) ? board.viewport : small;
  const layout = size === small ? compact(selected, leaf, query)
                                : full(selected, leaf, query, size === wide);
  return compileScreen({ layout, theme: board.theme, viewport: size }, leaf);
}
