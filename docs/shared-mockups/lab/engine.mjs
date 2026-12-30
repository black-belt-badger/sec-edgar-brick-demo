import { createSession } from '@tinyactors/scxmljs';
import { parseSpecContent } from './.studio/dist/index.js';

export function load(read, stem, encode) {
  const board = parseSpecContent(read(stem + '.tui.yaml'));
  const views = new Map(board.states.map(v => [v.name, v]));
  async function start() {
    const s = await createSession(read(stem + '.scxml'));
    s.start();
    return s;
  }
  async function press(s, key) {
    s.send(...encode(key));
    await s.settled();
  }
  return { board, views, start, press };
}
export const fits = ({ cols, rows }, w, h) => cols <= w && rows <= h;
export function displayLines(screen, mono) {
  return mono ? screen.cells.map(row => row.map(cell => cell.char).join(''))
              : screen.ansi.split('\n');
}
