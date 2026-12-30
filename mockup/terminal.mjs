import { emitKeypressEvents } from 'node:readline';
import { stdin, stdout } from 'node:process';
import { start, press, project, fitsPreview, displayLines, generated, readDesign } from './preview.mjs';

const mono = process.argv.includes('--mono') || Boolean(process.env.NO_COLOR);

if (process.argv.includes('--help')) {
  console.log('Usage: ./play [--generated] [--mono]    Use Haskell artifacts or suppress color');
  if (generated) console.log(readDesign('guide.md').split('\n').slice(1).join('\n'));
  else {
    console.log('Offline EDGAR mockup    Up/Down select    Home/End jump    / find form');
    console.log('Enter find first    Esc cancel or quit    q quit list    Ctrl+C exit');
  }
  process.exit(0);
}
if (!stdin.isTTY || !stdout.isTTY || process.env.TERM === 'dumb') {
  console.error('Open ./play in an interactive terminal with ANSI support.');
  process.exit(1);
}

const session = await start();
const originalRaw = stdin.isRaw;
let closed = false;
let pasting = false;
let pending = Promise.resolve();
let scheduled;

function close(code = 0, error) {
  if (closed) return;
  closed = true;
  clearImmediate(scheduled);
  stdin.removeListener('keypress', onKey);
  stdout.removeListener('resize', resize);
  stdin.pause();
  try {
    stdin.setRawMode(originalRaw);
  } finally {
    stdout.write('\x1b[0m\x1b[?2004l\x1b[?25h\x1b[?1049l');
    session.dispose();
  }
  if (error) console.error(error);
  process.exitCode = code;
}

function draw(clear = false) {
  if (closed) return;
  try {
    const { columns, rows } = stdout;
    const screen = project(session, columns, rows);
    const lines = screen ? displayLines(screen, mono) :
      ['Resize to 40x10', 'Ctrl+C exits'].slice(0, rows).map(line => line.slice(0, columns));
    const top = 1 + Math.floor((rows - lines.length) / 2);
    const left = screen ? 1 + Math.floor((columns - screen.viewport.cols) / 2) : 1;
    const frame = lines.map((line, i) => '\x1b[' + (top + i) + ';' + left + 'H' + line).join('');
    stdout.write((clear ? '\x1b[2J' : '') + frame + '\x1b[0m');
  } catch (error) { close(1, error); }
}

function resize() { draw(true); }

function onKey(text, key) {
  if (!pasting && key.ctrl && key.name === 'c') return close(130);
  if (key.name === 'paste-start') { pasting = true; return; }
  if (key.name === 'paste-end') { pasting = false; return; }
  if (key.ctrl || (key.meta && key.name !== 'escape') || !fitsPreview(stdout.columns, stdout.rows)) return;

  const paste = pasting;
  const event = text?.length === 1 && text >= ' ' && text <= '~' ? text :
    key.name === 'return' ? 'enter' : key.name;
  if (!event || (paste && event.length !== 1)) return;
  pending = pending.then(async () => {
    if (closed || (paste && !session.activeStateIds().includes('find'))) return;
    await press(session, event);
    if (closed) return;
    if (session.status === 'done') return close();
    if (!scheduled) scheduled = setImmediate(() => { scheduled = undefined; draw(); });
  }).catch(error => close(1, error));
}

for (const [signal, code] of [['SIGHUP', 129], ['SIGINT', 130], ['SIGTERM', 143]]) {
  process.once(signal, () => close(code));
}
stdin.once('end', () => close());
stdin.once('error', error => close(1, error));
try {
  stdin.setRawMode(true);
  emitKeypressEvents(stdin, { escapeCodeTimeout: 75 });
  stdin.on('keypress', onKey);
  stdout.on('resize', resize);
  stdout.write('\x1b[?1049h\x1b[?25l\x1b[?2004h');
  draw(true);
} catch (error) { close(1, error); }
