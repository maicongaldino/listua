import test from 'node:test';
import assert from 'node:assert/strict';
import {
  bumpSemVer,
  detectIncrement,
  parsePubspecVersion,
  prependChangelog,
  updateDirectoryBuildProps,
  updatePubspecContent
} from '../tools/release/preparar-release.mjs';

test('parsePubspecVersion extrai versão SemVer e buildNumber', () => {
  const res = parsePubspecVersion('name: listua_app\nversion: 1.2.3+14\n');
  assert.deepEqual(res, { version: '1.2.3', buildNumber: 14 });
});

test('detectIncrement identifica patch, minor e major com Gitmoji', () => {
  assert.equal(detectIncrement(['🐛 fix(api): corrige bug', '♻️ refactor(app): limpa código']), 'patch');
  assert.equal(detectIncrement(['🐛 fix(api): ajuste', '✨ feat(ux): adiciona undo']), 'minor');
  assert.equal(detectIncrement(['✨ feat(api)!: quebra contrato antigo']), 'major');
  assert.equal(detectIncrement(['✨ feat(api): muda rota\n\nBREAKING CHANGE: remove v0']), 'major');
});

test('bumpSemVer incrementa corretamente major, minor e patch', () => {
  assert.equal(bumpSemVer('1.0.0', 'patch'), '1.0.1');
  assert.equal(bumpSemVer('1.0.4', 'minor'), '1.1.0');
  assert.equal(bumpSemVer('1.3.2', 'major'), '2.0.0');
});

test('atualiza pubspec.yaml, Directory.Build.props e CHANGELOG.md em sincronia', () => {
  const pub = updatePubspecContent('name: listua_app\nversion: 1.0.0+1\n', '1.1.0', 2);
  assert.match(pub, /^version: 1\.1\.0\+2$/m);

  const props = updateDirectoryBuildProps(
    '<Project><PropertyGroup><Version>1.0.0</Version><AssemblyVersion>1.0.0.0</AssemblyVersion><FileVersion>1.0.0.0</FileVersion></PropertyGroup></Project>',
    '1.1.0'
  );
  assert.ok(props.includes('<Version>1.1.0</Version>'));
  assert.ok(props.includes('<AssemblyVersion>1.1.0.0</AssemblyVersion>'));

  const ch = prependChangelog(
    '# Changelog\n\n## [v1.0.0] — 2026-12-29\n- Inicial\n',
    '1.1.0',
    '2026-12-30',
    ['✨ feat(ux): adiciona filtro', 'Merge pull request #5']
  );
  assert.ok(ch.includes('## [v1.1.0] — 2026-12-30\n- ✨ feat(ux): adiciona filtro'));
  assert.ok(!ch.includes('Merge pull request #5'));
});
