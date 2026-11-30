import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import test from 'node:test';
import {
  ensureLulusRemoved,
  evaluate,
  isNotFound,
  parseDependencies,
  parseLinkedIssues,
  resultLabels,
} from './review-gate.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const script = path.join(here, 'review-gate.mjs');
const passFixture = path.join(here, 'fixtures', 'review-gate-pass.json');
const failFixture = path.join(here, 'fixtures', 'review-gate-fail.json');

function pull(body, extra = {}) {
  return {
    body,
    additions: 20,
    deletions: 2,
    head: { ref: 'feat/6-database-sqflite' },
    user: { login: 'PonMaplee' },
    ...extra,
  };
}

function issue(extra = {}) {
  return {
    number: 6,
    state: 'open',
    labels: [{ name: 'mangde' }, { name: 'siap' }],
    assignees: [{ login: 'PonMaplee' }],
    body: '**Tergantung:** tidak ada',
    ...extra,
  };
}

const ringkasan = [
  '## Ringkasan',
  '',
  'Menambahkan penyimpanan sqflite dan transaksi nomor antrean.',
  '',
  'Closes #6',
  '',
  '## Cara menguji',
  '',
  '1. Jalankan flutter test.',
  '2. Simpan tiga servis, pastikan nomor berurutan.',
  '',
].join('\n');

function lulus(extra = {}) {
  return evaluate({
    pull: pull(ringkasan, extra.pull),
    files: extra.files || [
      { filename: 'lib/data/service_dao.dart' },
      { filename: 'test/data/service_dao_test.dart' },
    ],
    issue: extra.issue || issue(),
    dependencies: extra.dependencies || [],
    analyze: extra.analyze || 'success',
    test: extra.test || 'success',
  });
}

function check(result, key) {
  return result.checks.find((item) => item.key === key);
}

test('tepat satu Closes lulus, nol atau dua gagal', () => {
  assert.deepEqual(parseLinkedIssues('Closes #6'), [6]);
  assert.deepEqual(parseLinkedIssues('Closes #6\nFixes #7'), [6, 7]);
  assert.deepEqual(parseLinkedIssues('prefix #6 tidak dihitung'), []);
  assert.equal(check(lulus(), 'linked').ok, true);

  const kosong = lulus({
    pull: {
      body: ringkasan.replace('Closes #6', 'tanpa tiket'),
    },
  });
  assert.equal(check(kosong, 'linked').ok, false);

  const ganda = lulus({
    pull: { body: `${ringkasan}\nFixes #7\n` },
  });
  assert.equal(check(ganda, 'linked').ok, false);
  assert.match(check(ganda, 'linked').detail, /#6, #7/);
});

test('semua baris Tergantung dan bagian Tergantung pada dibaca', () => {
  const body = [
    '**PIC:** Mangde | **Tergantung:** #7, #8',
    '**Status:** Siap dikerjakan setelah #9.',
    '**Tergantung:** tidak ada',
    '',
    '## Tergantung pada',
    '',
    '#6 untuk urutan kerja. #28 sudah selesai.',
    '',
    '## Catatan untuk agen AI',
    '',
    'Koordinasikan dengan #14.',
    '',
  ].join('\n');

  assert.deepEqual(parseDependencies(body), [7, 8, 6, 28]);
  assert.deepEqual(
    parseDependencies('Baris pertama **Tergantung:**\n**Tergantung:** #4'),
    [4]
  );
  assert.deepEqual(parseDependencies('## Tergantung pada\n\ntidak ada\n'), []);
});

test('tiket tanpa siap atau masih blocked ditolak', () => {
  assert.equal(check(lulus(), 'siap').ok, true);

  const tanpaSiap = lulus({
    issue: issue({ labels: [{ name: 'mangde' }] }),
  });
  assert.equal(check(tanpaSiap, 'siap').ok, false);
  assert.match(check(tanpaSiap, 'siap').detail, /siap belum ada/);

  const blocked = lulus({
    issue: issue({ labels: [{ name: 'mangde' }, { name: 'siap' }, { name: 'blocked' }] }),
  });
  assert.equal(check(blocked, 'siap').ok, false);
  assert.match(check(blocked, 'siap').detail, /blocked masih terpasang/);
});

test('nama branch harus diawali feat, fix, atau docs dan nomor tiket', () => {
  assert.equal(check(lulus(), 'branch').ok, true);
  for (const ref of ['fix/6-status', 'docs/6-catatan']) {
    assert.equal(check(lulus({ pull: { head: { ref } } }), 'branch').ok, true, ref);
  }
  for (const ref of ['6-database-sqflite', 'feat/16-lain', 'feature/6-salah', 'feat/6']) {
    assert.equal(check(lulus({ pull: { head: { ref } } }), 'branch').ok, false, ref);
  }
});

test('pembuat PR harus PIC atau assignee, Teslakw dikecualikan', () => {
  assert.equal(check(lulus(), 'author').ok, true);

  const pemilik = lulus({ pull: { user: { login: 'Teslakw' } } });
  assert.equal(check(pemilik, 'author').ok, true);

  const assignee = lulus({
    pull: { user: { login: 'kadekmahesa28' } },
    issue: issue({ assignees: [{ login: 'kadekmahesa28' }] }),
  });
  assert.equal(check(assignee, 'author').ok, true);
  assert.match(check(assignee, 'author').detail, /assignee/);

  const orangLain = lulus({ pull: { user: { login: 'kadekmahesa28' } } });
  assert.equal(check(orangLain, 'author').ok, false);
  assert.match(check(orangLain, 'author').detail, /PonMaplee/);
});

test('pemeriksaan lama tetap menolak area, ringkasan, dan test', () => {
  const result = lulus({
    pull: {
      body: '## Ringkasan\n\nPendek.\n\nCloses #6\n\n## Cara menguji\n\nPendek.\n',
      additions: 500,
      deletions: 0,
    },
    files: [{ filename: 'lib/services/whatsapp_service.dart' }, { filename: '.env' }],
    dependencies: [{ number: 5, state: 'open' }],
    analyze: 'failure',
    test: 'failure',
  });

  assert.equal(result.passed, false);
  assert.equal(check(result, 'sensitive').ok, false);
  assert.equal(check(result, 'area').ok, false);
  assert.equal(check(result, 'summary').ok, false);
  assert.equal(check(result, 'testing').ok, false);
  assert.equal(check(result, 'dependencies').ok, false);
  assert.equal(check(result, 'analyze').ok, false);
  assert.equal(check(result, 'test').ok, false);
  assert.equal(result.warnings.length, 2);
});

test('hasil gagal melepas lulus, hasil lulus melepas revisi', () => {
  assert.deepEqual(resultLabels(false), { add: 'revisi', remove: 'lulus' });
  assert.deepEqual(resultLabels(true), { add: 'lulus', remove: 'revisi' });
});

test('penghapusan lulus menganggap 404 sebagai sudah bersih', async () => {
  const calls = [];
  await ensureLulusRemoved(async (requestPath, options) => {
    calls.push({ requestPath, options });
    throw new Error('404 Label does not exist');
  }, 'Teslakw/antrean-servis', 12);
  assert.equal(calls.length, 1);
  assert.match(calls[0].requestPath, /\/labels\/lulus$/);
  assert.equal(calls[0].options.method, 'DELETE');
  assert.equal(isNotFound(new Error('404 Label does not exist')), true);

  await assert.rejects(
    ensureLulusRemoved(async () => {
      throw new Error('500 Server Error');
    }, 'Teslakw/antrean-servis', 12)
  );
});

test('fixture dry run tetap sesuai hasilnya', () => {
  const lulusRun = spawnSync(process.execPath, [script], {
    env: { ...process.env, DRY_RUN: '1', FIXTURE: passFixture },
    encoding: 'utf8',
  });
  assert.equal(lulusRun.status, 0, lulusRun.stderr || lulusRun.stdout);

  const gagalRun = spawnSync(process.execPath, [script], {
    env: { ...process.env, DRY_RUN: '1', FIXTURE: failFixture },
    encoding: 'utf8',
  });
  assert.equal(gagalRun.status, 1, gagalRun.stdout);
  const gagal = JSON.parse(gagalRun.stdout);
  assert.equal(gagal.passed, false);
  assert.equal(check(gagal, 'siap').ok, false);
  assert.equal(check(gagal, 'linked').ok, false);
});
