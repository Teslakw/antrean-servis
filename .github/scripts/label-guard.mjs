import path from 'node:path';
import process from 'node:process';
import { pathToFileURL } from 'node:url';

const TOKEN = process.env.GITHUB_TOKEN;
const REPO = process.env.GITHUB_REPOSITORY;
const GUARDED = {
  siap: 'siap',
  blocked: 'blocked',
  lulus: 'lulus',
};
const ALLOWED_ACTORS = new Set(['teslakw', 'github-actions[bot]']);

export function decide({ actor, label, action }) {
  const canonical = GUARDED[(label || '').toLowerCase()];
  if (!canonical) {
    return { act: false, reason: 'label-bukan-jaga' };
  }
  if (ALLOWED_ACTORS.has((actor || '').toLowerCase())) {
    return { act: false, reason: 'pelaku-diizinkan', label: canonical };
  }
  if (action === 'labeled') {
    return { act: true, revert: 'remove', reason: 'pasang-tanpa-izin', label: canonical };
  }
  if (action === 'unlabeled') {
    return { act: true, revert: 'restore', reason: 'lepas-tanpa-izin', label: canonical };
  }
  return { act: false, reason: 'aksi-tidak-dikenal', label: canonical };
}

export function commentBody(label, actor) {
  return [
    '<!-- penjaga-label -->',
    `Label \`${label}\` dikembalikan. Hanya Teslakw atau bot GitHub Actions yang boleh mengubah \`siap\`, \`blocked\`, dan \`lulus\`. Perubahan dari @${actor} tidak dipakai.`,
  ].join('\n');
}

async function api(requestPath, options = {}) {
  const response = await fetch(`https://api.github.com${requestPath}`, {
    ...options,
    headers: {
      accept: 'application/vnd.github+json',
      authorization: `Bearer ${TOKEN}`,
      'x-github-api-version': '2022-11-28',
      'content-type': 'application/json',
      ...(options.headers || {}),
    },
  });
  if (response.status === 204) return null;
  const text = await response.text();
  const body = text ? JSON.parse(text) : {};
  if (!response.ok) {
    throw new Error(`${response.status} ${body.message || 'GitHub API gagal'}`);
  }
  return body;
}

function isNotFound(error) {
  return /\b404\b/.test(String(error?.message || error));
}

async function comment(number, label, actor) {
  await api(`/repos/${REPO}/issues/${number}/comments`, {
    method: 'POST',
    body: JSON.stringify({ body: commentBody(label, actor) }),
  });
}

async function main() {
  const actor = process.env.ACTOR || '';
  const decision = decide({
    actor,
    label: process.env.LABEL_NAME || '',
    action: process.env.EVENT_ACTION || '',
  });

  if (!decision.act) {
    console.log(`Tidak ada perubahan: ${decision.reason}`);
    return;
  }

  const number = Number(process.env.ISSUE_NUMBER);
  if (!Number.isInteger(number) || number <= 0) {
    throw new Error('ISSUE_NUMBER wajib diisi.');
  }
  if (!TOKEN || !REPO) {
    throw new Error('GITHUB_TOKEN dan GITHUB_REPOSITORY wajib diisi.');
  }

  if (decision.revert === 'remove') {
    try {
      await api(
        `/repos/${REPO}/issues/${number}/labels/${encodeURIComponent(decision.label)}`,
        { method: 'DELETE' }
      );
    } catch (error) {
      if (isNotFound(error)) {
        console.log(`Label ${decision.label} sudah tidak ada.`);
        return;
      }
      throw error;
    }
  } else {
    await api(`/repos/${REPO}/issues/${number}/labels`, {
      method: 'POST',
      body: JSON.stringify({ labels: [decision.label] }),
    });
  }

  await comment(number, decision.label, actor);
  console.log(`Label ${decision.label} dikembalikan.`);
}

function isDirectRun() {
  const entry = process.argv[1];
  if (!entry) return false;
  return import.meta.url === pathToFileURL(path.resolve(entry)).href;
}

if (isDirectRun()) {
  main().catch((error) => {
    console.error(error.message);
    process.exit(1);
  });
}
