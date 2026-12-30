// Offline thought experiment for the research note. No app, SEC client or live data.
import assert from 'node:assert/strict';
import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { DatabaseSync } from 'node:sqlite';

const dir = mkdtempSync(join(tmpdir(), 'filing-replay-'));
const path = join(dir, 'sample.db');
const db = new DatabaseSync(path);
let reader;
try {
  console.log('SQLite', db.prepare('SELECT sqlite_version() AS v').get().v);
  db.exec(`
    PRAGMA foreign_keys=ON;
    CREATE TABLE observation(
      id INTEGER PRIMARY KEY, cik TEXT NOT NULL, accession TEXT NOT NULL,
      form TEXT NOT NULL, filed TEXT NOT NULL, filename TEXT
    ) STRICT;
    INSERT INTO observation VALUES
      (1,'0000000042','0000000099-25-000018','10-K/A','2025-12-03','amend-2025.htm'),
      (2,'0000000042','0000000099-25-000017','10-K',  '2025-11-14','annual-2025.htm'),
      (3,'0000000042','0000000099-25-000016','8-K',   '2025-11-06',NULL),
      (4,'0000000042','0000000099-24-000011','10-K',  '2024-11-15','annual-2024.htm');
    CREATE TABLE fact(
      position INTEGER PRIMARY KEY, request TEXT UNIQUE NOT NULL,
      stream TEXT NOT NULL, version INTEGER NOT NULL,
      kind TEXT NOT NULL CHECK(kind IN ('FindingSaved','FindingRevised')),
      evidence INTEGER NOT NULL REFERENCES observation(id), note TEXT NOT NULL,
      UNIQUE(stream,version)
    ) STRICT;
    CREATE TABLE current_finding(
      stream TEXT PRIMARY KEY, version INTEGER NOT NULL,
      evidence INTEGER NOT NULL REFERENCES observation(id), note TEXT NOT NULL
    ) STRICT;
  `);
  const latest = () => db.prepare('SELECT * FROM current_finding ORDER BY stream').all();
  const events = () => db.prepare('SELECT * FROM fact ORDER BY position').all();
  const apply = db.prepare(`
    INSERT INTO current_finding VALUES (?,?,?,?)
    ON CONFLICT(stream) DO UPDATE SET version=excluded.version,
      evidence=excluded.evidence, note=excluded.note
  `);
  function project(e) {
    const current = db.prepare('SELECT version FROM current_finding WHERE stream=?').get(e.stream);
    assert.equal(e.version, (current?.version ?? 0) + 1, 'non-contiguous stream');
    assert.equal(e.kind, current ? 'FindingRevised' : 'FindingSaved');
    // Both events carry the complete new content of this one synthetic finding.
    apply.run(e.stream, e.version, e.evidence, e.note);
  }
  function transact(work) {
    db.exec('BEGIN IMMEDIATE');
    try {
      const result = work();
      db.exec('COMMIT');
      return result;
    } catch (e) {
      db.exec('ROLLBACK');
      throw e;
    }
  }
  // One event per accepted command in this deliberately tiny example.
  function save(request, expectedVersion, evidence, note, interrupt = false) {
    return transact(() => {
      const stream = 'review-1';
      const previous = db.prepare('SELECT * FROM fact WHERE request=?').get(request);
      if (previous) {
        assert.deepEqual([previous.stream, previous.version - 1, previous.evidence, previous.note],
                         [stream, expectedVersion, evidence, note], 'request reused with changed intent');
        return previous.position;
      }
      const head = db.prepare('SELECT max(version) AS v FROM fact WHERE stream=?').get(stream);
      assert.equal(head.v ?? 0, expectedVersion, 'stale version');
      const event = db.prepare(`
        INSERT INTO fact(request,stream,version,kind,evidence,note)
        VALUES (?,?,?,?,?,?) RETURNING *
      `).get(request, stream, expectedVersion + 1,
             expectedVersion ? 'FindingRevised' : 'FindingSaved', evidence, note);
      if (interrupt) throw Error('interrupted before projection');
      project(event);
      return event.position;
    });
  }

  reader = new DatabaseSync(path, { readOnly: true });
  const count = () => reader.prepare('SELECT count(*) AS n FROM fact').get().n;
  const query = reader.prepare(`
    SELECT accession, filename FROM observation WHERE cik=? AND filed>=? AND filed<?
    ORDER BY filed DESC, accession
  `);
  const range = () => query.all('0000000042','2025-01-01','2026-01-01');
  assert.equal(range().length, 3);
  assert.equal(range().filter(x => x.filename === null).length, 1);
  assert.equal(count(), 0);
  assert.throws(() => reader.exec('DELETE FROM observation'), /readonly/);
  console.log('PASS local query returned three rows, one missing filename, zero events');

  const saved = ['cmd-1', 0, 2, 'Original annual filing'];
  const receipt = save(...saved);
  assert.throws(() => save('cmd-1', 0, 1, 'Different intent'), /changed intent/);
  assert.throws(() => save('cmd-2', 0, 1, 'Stale'), /stale version/);
  assert.throws(() => save('cmd-2', 1, 1, 'Amendment', true), /interrupted/);
  assert.equal(count(), 1);
  assert.equal(latest()[0].evidence, 2);
  save('cmd-2', 1, 1, 'Amendment');
  assert.equal(save(...saved), receipt); // A lost reply retried after a later edit.
  assert.equal(count(), 2);
  assert.equal(latest()[0].evidence, 1);
  console.log('PASS retries, conflicting intent, stale edit and rollback before projection');

  const expected = latest();
  transact(() => {
    db.exec('DELETE FROM current_finding');
    const [first, second] = events();
    project(first);
    assert.equal(latest()[0].evidence, 2);
    project(second);
    assert.deepEqual(latest(), expected);
  });
  assert.equal(count(), 2);
  assert.equal(db.prepare('PRAGMA integrity_check').get().integrity_check, 'ok');
  assert.deepEqual(db.prepare('PRAGMA foreign_key_check').all(), []);
  console.log('PASS historical and current findings rebuilt offline with no new facts');
} finally {
  reader?.close();
  db.close();
  rmSync(dir, { recursive: true, force: true });
}
