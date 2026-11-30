import assert from 'node:assert/strict';
import test from 'node:test';
import { commentBody, decide } from './label-guard.mjs';

test('label di luar jaga tidak diubah', () => {
  assert.equal(decide({ actor: 'PonMaplee', label: 'revisi', action: 'labeled' }).act, false);
  assert.equal(decide({ actor: 'PonMaplee', label: 'mangde', action: 'unlabeled' }).act, false);
});

test('Teslakw dan bot GitHub Actions boleh mengubah label jaga', () => {
  for (const actor of ['Teslakw', 'teslakw', 'github-actions[bot]']) {
    for (const label of ['siap', 'blocked', 'lulus']) {
      const pasang = decide({ actor, label, action: 'labeled' });
      const lepas = decide({ actor, label, action: 'unlabeled' });
      assert.equal(pasang.act, false, actor + label);
      assert.equal(lepas.act, false, actor + label);
    }
  }
});

test('anggota yang memasang atau melepas label jaga dibalikkan', () => {
  for (const actor of ['PonMaplee', 'kadekmahesa28']) {
    for (const label of ['siap', 'Blocked', 'lulus']) {
      const pasang = decide({ actor, label, action: 'labeled' });
      assert.equal(pasang.act, true);
      assert.equal(pasang.revert, 'remove');
      assert.equal(pasang.label, label.toLowerCase());

      const lepas = decide({ actor, label, action: 'unlabeled' });
      assert.equal(lepas.act, true);
      assert.equal(lepas.revert, 'restore');
    }
  }
});

test('komentar singkat menyebut label dan pelaku', () => {
  const body = commentBody('siap', 'PonMaplee');
  assert.match(body, /penjaga-label/);
  assert.match(body, /`siap`/);
  assert.match(body, /@PonMaplee/);
  assert.equal(body.includes('\u2014'), false);
});
