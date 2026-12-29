#!/usr/bin/env node
import { execSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const SEMVER_RE = /^(\d+)\.(\d+)\.(\d+)$/;

/**
 * Lê a versão atual (X.Y.Z) e o build number (+N) de `app/pubspec.yaml`.
 */
export function parsePubspecVersion(pubspecContent) {
  const match = pubspecContent.match(/^version:\s*(\d+\.\d+\.\d+)\+(\d+)\s*$/m);
  if (!match) {
    throw new Error('Campo version: X.Y.Z+N não encontrado em app/pubspec.yaml.');
  }
  return { version: match[1], buildNumber: Number(match[2]) };
}

/**
 * Detecta o incremento SemVer (major | minor | patch) a partir das mensagens de commit.
 * Suporta Conventional Commits com ou sem prefixo Gitmoji.
 */
export function detectIncrement(commitMessages) {
  let bump = 'patch';
  for (const raw of commitMessages) {
    const msg = raw.trim();
    if (!msg) continue;
    if (/BREAKING CHANGE/i.test(msg) || /^[^\w\s]*\s*\w+(\([^)]+\))?!:/.test(msg)) {
      return 'major';
    }
    if (/^[^\w\s]*\s*feat(\([^)]+\))?:/.test(msg)) {
      bump = 'minor';
    }
  }
  return bump;
}

/**
 * Incrementa uma versão SemVer X.Y.Z.
 */
export function bumpSemVer(currentVersion, increment) {
  const match = currentVersion.match(SEMVER_RE);
  if (!match) throw new Error(`Versão inválida: ${currentVersion}`);
  let [, major, minor, patch] = match.map(Number);

  if (increment === 'major') {
    major += 1;
    minor = 0;
    patch = 0;
  } else if (increment === 'minor') {
    minor += 1;
    patch = 0;
  } else if (increment === 'patch') {
    patch += 1;
  } else {
    throw new Error(`Incremento inválido: ${increment}`);
  }
  return `${major}.${minor}.${patch}`;
}

export function updatePubspecContent(content, nextVersion, nextBuild) {
  return content.replace(
    /^version:\s*\d+\.\d+\.\d+\+\d+\s*$/m,
    `version: ${nextVersion}+${nextBuild}`
  );
}

export function updateDirectoryBuildProps(content, nextVersion) {
  return content
    .replace(/<Version>[^<]+<\/Version>/, `<Version>${nextVersion}</Version>`)
    .replace(/<AssemblyVersion>[^<]+<\/AssemblyVersion>/, `<AssemblyVersion>${nextVersion}.0</AssemblyVersion>`)
    .replace(/<FileVersion>[^<]+<\/FileVersion>/, `<FileVersion>${nextVersion}.0</FileVersion>`);
}

export function prependChangelog(content, nextVersion, dateIso, commitSubjects) {
  const lines = commitSubjects
    .map((s) => s.trim())
    .filter((s) => s && !s.startsWith('Merge ') && !s.includes('chore(release):'))
    .map((s) => `- ${s}`);

  const bullets = lines.length > 0 ? lines.join('\n') : '- Manutenção e ajustes internos.';
  const section = `## [v${nextVersion}] — ${dateIso}\n${bullets}\n\n`;

  const firstHeaderIdx = content.indexOf('\n## [');
  if (firstHeaderIdx === -1) {
    return `${content.trimEnd()}\n\n${section}`;
  }
  return `${content.slice(0, firstHeaderIdx + 1)}${section}${content.slice(firstHeaderIdx + 1)}`;
}

function getCommitsSinceLastTag(repoRoot) {
  let range = 'HEAD';
  try {
    const lastTag = execSync('git describe --tags --abbrev=0', {
      cwd: repoRoot,
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'ignore']
    }).trim();
    if (lastTag) range = `${lastTag}..HEAD`;
  } catch {
    // Sem tags anteriores
  }

  const subjects = execSync(`git log ${range} --pretty=format:%s`, {
    cwd: repoRoot,
    encoding: 'utf8'
  })
    .split('\n')
    .filter(Boolean);

  const bodies = execSync(`git log ${range} --pretty=format:%B---END---`, {
    cwd: repoRoot,
    encoding: 'utf8'
  })
    .split('---END---')
    .filter((s) => s.trim().length > 0);

  return { range, subjects, bodies };
}

function main() {
  const args = process.argv.slice(2);
  const incArg = args.find((a) => a.startsWith('--increment='))?.split('=')[1] ?? 'auto';
  const apply = args.includes('--apply');

  const scriptDir = path.dirname(fileURLToPath(import.meta.url));
  const repoRoot = path.resolve(scriptDir, '../..');

  const pubspecPath = path.join(repoRoot, 'app/pubspec.yaml');
  const propsPath = path.join(repoRoot, 'backend/Directory.Build.props');
  const changelogPath = path.join(repoRoot, 'CHANGELOG.md');

  const pubspec = readFileSync(pubspecPath, 'utf8');
  const { version: currentVersion, buildNumber } = parsePubspecVersion(pubspec);
  const { range, subjects, bodies } = getCommitsSinceLastTag(repoRoot);

  const resolvedIncrement = incArg === 'auto' ? detectIncrement(bodies) : incArg;
  const nextVersion = bumpSemVer(currentVersion, resolvedIncrement);
  const nextBuild = buildNumber + 1;
  const dateIso = new Date().toISOString().slice(0, 10);

  if (apply) {
    writeFileSync(pubspecPath, updatePubspecContent(pubspec, nextVersion, nextBuild), 'utf8');
    const props = readFileSync(propsPath, 'utf8');
    writeFileSync(propsPath, updateDirectoryBuildProps(props, nextVersion), 'utf8');
    const changelog = readFileSync(changelogPath, 'utf8');
    writeFileSync(
      changelogPath,
      prependChangelog(changelog, nextVersion, dateIso, subjects),
      'utf8'
    );
  }

  console.log(
    JSON.stringify({
      currentVersion,
      nextVersion,
      nextBuild,
      increment: resolvedIncrement,
      range,
      applied: apply
    })
  );
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  main();
}
