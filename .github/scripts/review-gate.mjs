import fs from 'node:fs/promises';
import path from 'node:path';
import process from 'node:process';
import { pathToFileURL } from 'node:url';

const TOKEN = process.env.GITHUB_TOKEN;
const REPO = process.env.GITHUB_REPOSITORY;
const PR_NUMBER = Number(process.env.PR_NUMBER);
const ANALYZE_RESULT = process.env.ANALYZE_RESULT || 'success';
const TEST_RESULT = process.env.TEST_RESULT || 'success';
const MARKER = '<!-- review-gate -->';
const PIC_LABELS = ['owner', 'mangde', 'mahesa'];
const OWNER_LOGIN = 'teslakw';
const PIC_LOGINS = {
  owner: 'Teslakw',
  mangde: 'PonMaplee',
  mahesa: 'kadekmahesa28',
};
const policy = JSON.parse(
  await fs.readFile(new URL('./review-policy.json', import.meta.url), 'utf8')
);

export function parseLinkedIssues(body) {
  const pattern = /\b(?:closes|close|fixes|fix|resolves|resolve)\s+#(\d+)/gi;
  return [...(body || '').matchAll(pattern)].map((match) => Number(match[1]));
}

export function parseDependencies(body) {
  const text = (body || '').replace(/\r\n/g, '\n');
  const found = [];
  const seen = new Set();

  function addFrom(row) {
    for (const match of row.matchAll(/#(\d+)/g)) {
      const number = Number(match[1]);
      if (seen.has(number)) continue;
      seen.add(number);
      found.push(number);
    }
  }

  let inSection = false;
  for (const row of text.split('\n')) {
    const heading = /^#{1,6}[ \t]+/.test(row);
    if (heading) {
      inSection = /^#{1,6}[ \t]+Tergantung\b/i.test(row);
    }
    if (/Tergantung:/i.test(row) || (inSection && !heading)) {
      addFrom(row);
    }
  }

  return found;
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

function labelNames(issue) {
  return (issue?.labels || []).map((label) =>
    typeof label === 'string' ? label : label.name
  );
}

function branchRef(pull) {
  if (!pull?.head) return '';
  if (typeof pull.head === 'string') return pull.head;
  return pull.head.ref || '';
}

function authorLogin(pull) {
  if (!pull) return '';
  if (typeof pull.user === 'string') return pull.user;
  return pull.user?.login || pull.author || '';
}

function assigneeLogins(issue) {
  const people = [];
  if (issue?.assignee?.login) people.push(issue.assignee.login);
  for (const person of issue?.assignees || []) {
    if (person?.login) people.push(person.login);
  }
  return [...new Set(people)];
}

function sameLogin(left, right) {
  return (left || '').toLowerCase() === (right || '').toLowerCase();
}

function branchMatches(branch, number) {
  if (!branch || !number) return false;
  return new RegExp(`^(feat|fix|docs)/${number}-`).test(branch);
}

export function resultLabels(passed) {
  return passed
    ? { add: 'lulus', remove: 'revisi' }
    : { add: 'revisi', remove: 'lulus' };
}

export function isNotFound(error) {
  return /\b404\b/.test(String(error?.message || error));
}

export function evaluate({ pull, files, issue, dependencies, analyze, test }) {
  const checks = [];
  const warnings = [];
  const fileNames = (files || []).map((file) => file.filename);
  const linkedIssues = parseLinkedIssues(pull?.body);
  const linkedIssue = linkedIssues.length === 1 ? linkedIssues[0] : null;
  const names = labelNames(issue);
  const branch = branchRef(pull);
  const author = authorLogin(pull);

  checks.push({
    key: 'linked',
    ok: linkedIssues.length === 1,
    label: 'PR menautkan tepat satu tiket',
    detail:
      linkedIssues.length === 1
        ? `Tiket #${linkedIssue}`
        : linkedIssues.length === 0
          ? 'Tulis tepat satu "Closes #<nomor>" di deskripsi PR.'
          : `Deskripsi menautkan lebih dari satu tiket: ${linkedIssues
              .map((number) => `#${number}`)
              .join(', ')}. Tulis tepat satu "Closes #<nomor>".`,
  });

  checks.push({
    key: 'issue-open',
    ok: Boolean(linkedIssue && issue && issue.state === 'open'),
    label: 'Tiket masih terbuka',
    detail:
      linkedIssues.length > 1
        ? 'Lebih dari satu tiket tertaut, jadi tiket tidak diperiksa.'
        : linkedIssues.length === 0
          ? 'Tiket tidak ditemukan.'
          : !issue
            ? 'Tiket tidak ditemukan.'
            : issue.state === 'open'
              ? `Tiket #${issue.number} terbuka`
              : `Tiket #${issue.number} sudah ditutup.`,
  });

  const pics = names.filter((name) => PIC_LABELS.includes(name));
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

  const hasSiap = names.includes('siap');
  const hasBlocked = names.includes('blocked');
  checks.push({
    key: 'siap',
    ok: Boolean(issue) && hasSiap && !hasBlocked,
    label: 'Tiket berlabel siap dan tidak blocked',
    detail: !issue
      ? 'Tiket tidak ditemukan.'
      : hasBlocked && !hasSiap
        ? 'Label blocked masih terpasang dan label siap belum ada.'
        : hasBlocked
          ? 'Label blocked masih terpasang.'
          : !hasSiap
            ? 'Label siap belum ada.'
            : 'Label siap ada dan blocked tidak ada.',
  });

  const assignees = assigneeLogins(issue);
  const picLogin = pic ? PIC_LOGINS[pic] : '';
  const authorIsOwner = sameLogin(author, OWNER_LOGIN);
  const authorIsPic = Boolean(picLogin) && sameLogin(author, picLogin);
  const authorIsAssignee = assignees.some((login) => sameLogin(login, author));
  const authorOk = Boolean(author) && (authorIsOwner || authorIsPic || authorIsAssignee);

  checks.push({
    key: 'author',
    ok: Boolean(issue) && authorOk,
    label: 'Pembuat PR adalah PIC atau assignee',
    detail: !issue
      ? 'Tiket tidak ditemukan.'
      : !author
        ? 'Pembuat PR tidak diketahui.'
        : authorIsOwner
          ? 'Pembuat PR adalah Teslakw (pemilik repo).'
          : authorIsPic
            ? `Pembuat PR @${author} sesuai PIC ${pic}.`
            : authorIsAssignee
              ? `Pembuat PR @${author} adalah assignee tiket.`
              : picLogin
                ? `Pembuat PR @${author} bukan PIC (${picLogin}) atau assignee tiket.`
                : `Pembuat PR @${author} bukan PIC atau assignee tiket.`,
  });

  const branchOk = branchMatches(branch, linkedIssue);
  checks.push({
    key: 'branch',
    ok: branchOk,
    label: 'Nama branch sesuai tiket',
    detail: !linkedIssue
      ? 'Tidak bisa memeriksa branch tanpa tepat satu tiket tertaut.'
      : !branch
        ? 'Nama branch kosong.'
        : branchOk
          ? `Branch ${branch} cocok dengan tiket #${linkedIssue}.`
          : `Branch ${branch} harus diawali feat/${linkedIssue}-, fix/${linkedIssue}-, atau docs/${linkedIssue}-.`,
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

  const summary = section(pull?.body, 'Ringkasan');
  const testing = section(pull?.body, 'Cara menguji');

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

  const changed = (pull?.additions || 0) + (pull?.deletions || 0);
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
  const body = await response.json();
  if (!response.ok) {
    throw new Error(`${response.status} ${body.message || 'GitHub API gagal'}`);
  }
  return body;
}

export async function ensureLulusRemoved(apiFn = api, repo = REPO, prNumber = PR_NUMBER) {
  try {
    await apiFn(
      `/repos/${repo}/issues/${prNumber}/labels/${encodeURIComponent('lulus')}`,
      { method: 'DELETE' }
    );
  } catch (error) {
    if (!isNotFound(error)) throw error;
  }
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
      ? 'Semua pemeriksaan lulus. Minta satu approval dari Teslakw. Merge hanya lewat pull request saat check gate dan analyze-and-test hijau. Jangan mulai tiket berikutnya sebelum PR ini di-merge.'
      : 'Perbaiki poin yang belum lulus, lalu push lagi. Gate akan berjalan otomatis.'
  );
  return lines.join('\n');
}

async function removeLabel(name) {
  try {
    await api(
      `/repos/${REPO}/issues/${PR_NUMBER}/labels/${encodeURIComponent(name)}`,
      { method: 'DELETE' }
    );
  } catch (error) {
    if (!isNotFound(error)) throw error;
  }
}

async function publish(result) {
  const body = commentBody(result);
  const comments = await api(`/repos/${REPO}/issues/${PR_NUMBER}/comments?per_page=100`);
  const existing = (comments || []).find((comment) => (comment.body || '').includes(MARKER));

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

  const { add, remove } = resultLabels(result.passed);
  await api(`/repos/${REPO}/issues/${PR_NUMBER}/labels`, {
    method: 'POST',
    body: JSON.stringify({ labels: [add] }),
  });
  await removeLabel(remove);
}

function isDirectRun() {
  const entry = process.argv[1];
  if (!entry) return false;
  return import.meta.url === pathToFileURL(path.resolve(entry)).href;
}

async function main() {
  if (process.env.DRY_RUN === '1') {
    const fixture = JSON.parse(await fs.readFile(process.env.FIXTURE, 'utf8'));
    const result = evaluate(fixture);
    console.log(JSON.stringify(result, null, 2));
    process.exit(result.passed ? 0 : 1);
  }

  if (!TOKEN || !REPO || !Number.isInteger(PR_NUMBER) || PR_NUMBER <= 0) {
    throw new Error('GITHUB_TOKEN, GITHUB_REPOSITORY, dan PR_NUMBER wajib diisi.');
  }

  await ensureLulusRemoved();
  if (process.env.STRIP_LULUS === '1') {
    console.log('Label lulus dilepas.');
    return;
  }

  try {
    const pull = await api(`/repos/${REPO}/pulls/${PR_NUMBER}`);
    const files = await api(`/repos/${REPO}/pulls/${PR_NUMBER}/files?per_page=100`);
    const linkedIssues = parseLinkedIssues(pull.body);
    const linked = linkedIssues.length === 1 ? linkedIssues[0] : null;
    const issue = linked ? await api(`/repos/${REPO}/issues/${linked}`) : null;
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
    console.log(result.passed ? 'Review gate lulus.' : 'Review gate meminta revisi.');
    if (!result.passed) {
      await ensureLulusRemoved();
      process.exit(1);
    }
  } catch (error) {
    try {
      await ensureLulusRemoved();
    } catch (stripError) {
      console.error(stripError.message);
    }
    throw error;
  }
}

if (isDirectRun()) {
  main().catch((error) => {
    console.error(error.message);
    process.exit(1);
  });
}
