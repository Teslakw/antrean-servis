import fs from 'node:fs/promises';
import process from 'node:process';

const TOKEN = process.env.GITHUB_TOKEN;
const REPO = process.env.GITHUB_REPOSITORY;
const PR_NUMBER = Number(process.env.PR_NUMBER);
const ANALYZE_RESULT = process.env.ANALYZE_RESULT || 'success';
const TEST_RESULT = process.env.TEST_RESULT || 'success';
const MARKER = '<!-- review-gate -->';
const PIC_LABELS = ['owner', 'mangde', 'mahesa'];

const policy = JSON.parse(
  await fs.readFile(new URL('./review-policy.json', import.meta.url), 'utf8')
);

function parseLinkedIssue(body) {
  const match = /(?:closes|close|fixes|fix|resolves|resolve)\s+#(\d+)/i.exec(body || '');
  return match ? Number(match[1]) : null;
}

function parseDependencies(body) {
  const line = (body || '')
    .split(/\r?\n/)
    .find((row) => /Tergantung:/i.test(row));
  if (!line) return [];
  return [...line.matchAll(/#(\d+)/g)].map((match) => Number(match[1]));
}

function cleanSection(text) {
  return (text || '')
    .replace(/<!--[\s\S]*?-->/g, '')
    .trim();
}

function section(body, name) {
  const pattern = new RegExp(
    `##\\s*${name}\\s*\\n([\\s\\S]*?)(?=\\n##\\s|$)`,
    'i'
  );
  const match = pattern.exec(body || '');
  return cleanSection(match ? match[1] : '');
}

function isSensitive(file) {
  return (policy.sensitive || []).some(
    (pattern) => file === pattern || file.endsWith(pattern)
  );
}

function isAllowed(file, pic) {
  const prefixes = [...(policy.areas[pic] || []), ...(policy.everyone || [])];
  return prefixes.some((prefix) =>
    prefix.endsWith('/') ? file.startsWith(prefix) : file === prefix
  );
}

function evaluate({ pull, files, issue, dependencies, analyze, test }) {
  const checks = [];
  const warnings = [];
  const fileNames = files.map((file) => file.filename);
  const linkedIssue = parseLinkedIssue(pull.body);

  checks.push({
    key: 'linked',
    ok: Boolean(linkedIssue),
    label: 'PR menautkan tiket',
    detail: linkedIssue ? `Tiket #${linkedIssue}` : 'Tulis "Closes #<nomor>" di deskripsi PR.',
  });

  checks.push({
    key: 'issue-open',
    ok: Boolean(issue && issue.state === 'open'),
    label: 'Tiket masih terbuka',
    detail: issue
      ? issue.state === 'open'
        ? `Tiket #${issue.number} terbuka`
        : `Tiket #${issue.number} sudah ditutup.`
      : 'Tiket tidak ditemukan.',
  });

  const pics = issue
    ? issue.labels.map((label) => label.name).filter((name) => PIC_LABELS.includes(name))
    : [];
  const pic = pics.length === 1 ? pics[0] : null;

  checks.push({
    key: 'pic',
    ok: Boolean(pic),
    label: 'Tiket punya satu label PIC',
    detail: pic
      ? `PIC: ${pic}`
      : pics.length === 0
        ? 'Tambahkan label owner, mangde, atau mahesa di tiket.'
        : `Label PIC ganda: ${pics.join(', ')}.`,
  });

  const openDependencies = (dependencies || []).filter(
    (dependency) => dependency.state !== 'closed'
  );
  checks.push({
    key: 'dependencies',
    ok: openDependencies.length === 0,
    label: 'Semua tiket prasyarat sudah ditutup',
    detail:
      openDependencies.length === 0
        ? 'Tidak ada prasyarat yang terbuka.'
        : `Masih terbuka: ${openDependencies
            .map((dependency) => `#${dependency.number}`)
            .join(', ')}.`,
  });

  checks.push({
    key: 'sensitive',
    ok: !fileNames.some(isSensitive),
    label: 'Tidak ada file sensitif',
    detail: fileNames.some(isSensitive)
      ? `File sensitif: ${fileNames.filter(isSensitive).join(', ')}.`
      : 'Bersih.',
  });

  const outside = pic ? fileNames.filter((file) => !isAllowed(file, pic)) : [];
  checks.push({
    key: 'area',
    ok: Boolean(pic) && outside.length === 0,
    label: 'File sesuai area PIC',
    detail: !pic
      ? 'Tidak bisa memeriksa area tanpa label PIC.'
      : outside.length === 0
        ? `Sesuai area ${pic}.`
        : `Di luar area ${pic}: ${outside.join(', ')}.`,
  });

  const summary = section(pull.body, 'Ringkasan');
  const testing = section(pull.body, 'Cara menguji');

  checks.push({
    key: 'summary',
    ok: summary.length >= 20,
    label: 'Deskripsi berisi ringkasan',
    detail:
      summary.length >= 20
        ? 'Ringkasan terisi.'
        : 'Bagian "## Ringkasan" masih kosong atau terlalu pendek.',
  });

  checks.push({
    key: 'testing',
    ok: testing.length >= 20,
    label: 'Deskripsi berisi cara menguji',
    detail:
      testing.length >= 20
        ? 'Cara menguji terisi.'
        : 'Bagian "## Cara menguji" masih kosong atau terlalu pendek.',
  });

  checks.push({
    key: 'analyze',
    ok: analyze === 'success',
    label: 'flutter analyze lulus',
    detail: analyze === 'success' ? 'Bersih.' : 'Perbaiki temuan analyze.',
  });

  checks.push({
    key: 'test',
    ok: test === 'success',
    label: 'flutter test lulus',
    detail: test === 'success' ? 'Semua test lulus.' : 'Perbaiki test yang gagal.',
  });

  const touchesLib = fileNames.some((file) => file.startsWith('lib/'));
  const touchesTest = fileNames.some(
    (file) => file.startsWith('test/') || file.endsWith('_test.dart')
  );
  if (touchesLib && !touchesTest) {
    warnings.push(
      'Kode di lib/ berubah tanpa perubahan di test/. Jelaskan pengujian manual di deskripsi atau tambahkan test.'
    );
  }

  const changed = (pull.additions || 0) + (pull.deletions || 0);
  if (changed > (policy.maxChangedLines || 400)) {
    warnings.push(
      `PR mengubah ${changed} baris. Pertimbangkan memecahnya supaya review lebih cepat.`
    );
  }

  return {
    checks,
    warnings,
    passed: checks.every((check) => check.ok),
    linkedIssue,
    pic,
  };
}

async function api(path, options = {}) {
  const response = await fetch(`https://api.github.com${path}`, {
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
  const body = await response.json();
  if (!response.ok) {
    throw new Error(`${response.status} ${body.message || 'GitHub API gagal'}`);
  }
  return body;
}

function commentBody(result) {
  const lines = [];
  lines.push(MARKER);
  lines.push(`## Review gate: ${result.passed ? 'LULUS' : 'REVISI'}`);
  lines.push('');
  lines.push('| Pemeriksaan | Hasil | Catatan |');
  lines.push('|---|---|---|');
  for (const check of result.checks) {
    lines.push(
      `| ${check.label} | ${check.ok ? 'lulus' : 'belum'} | ${check.detail.replace(/\|/g, '\\|')} |`
    );
  }
  if (result.warnings.length > 0) {
    lines.push('');
    lines.push('### Catatan tambahan');
    for (const warning of result.warnings) {
      lines.push(`- ${warning}`);
    }
  }
  lines.push('');
  lines.push(
    result.passed
      ? 'Semua pemeriksaan lulus. PR siap direview manusia, lalu merge. Jangan mulai tiket berikutnya sebelum PR ini di-merge.'
      : 'Perbaiki poin yang belum lulus, lalu push lagi. Gate akan berjalan otomatis.'
  );
  return lines.join('\n');
}

async function publish(result) {
  const body = commentBody(result);
  const comments = await api(`/repos/${REPO}/issues/${PR_NUMBER}/comments?per_page=100`);
  const existing = comments.find((comment) => comment.body.includes(MARKER));

  if (existing) {
    await api(`/repos/${REPO}/issues/comments/${existing.id}`, {
      method: 'PATCH',
      body: JSON.stringify({ body }),
    });
  } else {
    await api(`/repos/${REPO}/issues/${PR_NUMBER}/comments`, {
      method: 'POST',
      body: JSON.stringify({ body }),
    });
  }

  const add = result.passed ? 'lulus' : 'revisi';
  const remove = result.passed ? 'revisi' : 'lulus';

  await api(`/repos/${REPO}/issues/${PR_NUMBER}/labels`, {
    method: 'POST',
    body: JSON.stringify({ labels: [add] }),
  }).catch(() => {});
  await api(
    `/repos/${REPO}/issues/${PR_NUMBER}/labels/${encodeURIComponent(remove)}`,
    { method: 'DELETE' }
  ).catch(() => {});
}

async function main() {
  if (process.env.DRY_RUN === '1') {
    const fixture = JSON.parse(
      await fs.readFile(process.env.FIXTURE, 'utf8')
    );
    const result = evaluate(fixture);
    console.log(JSON.stringify(result, null, 2));
    process.exit(result.passed ? 0 : 1);
  }

  const pull = await api(`/repos/${REPO}/pulls/${PR_NUMBER}`);
  const files = await api(`/repos/${REPO}/pulls/${PR_NUMBER}/files?per_page=100`);
  const linked = parseLinkedIssue(pull.body);
  const issue = linked
    ? await api(`/repos/${REPO}/issues/${linked}`)
    : null;
  const dependencies = [];
  for (const number of issue ? parseDependencies(issue.body) : []) {
    dependencies.push(await api(`/repos/${REPO}/issues/${number}`));
  }

  const result = evaluate({
    pull,
    files,
    issue,
    dependencies,
    analyze: ANALYZE_RESULT,
    test: TEST_RESULT,
  });

  await publish(result);
  process.exit(result.passed ? 0 : 1);
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});
