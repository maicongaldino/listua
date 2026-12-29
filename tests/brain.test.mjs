import { test } from 'node:test';
import * as assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, writeFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname } from 'node:path';
import { validarBrain } from '../tools/brain/validate.mjs';

function tarefa(id, deps = [], status = 'planejada') {
  return `---\nid: ${id}\nstatus: ${status}\nfase: fundacao\ndependencias: [${deps.join(', ')}]\n---\n# Tarefa\n`;
}

function validar(alteracoes = {}) {
  const raiz = mkdtempSync(join(tmpdir(), 'listua-brain-'));
  try {
    const arquivos = {
      'brain/INDEX.md': '[Tarefas](tarefas/INDEX.md)\n[Decisões](decisoes/INDEX.md)\n',
      'brain/tarefas/INDEX.md': '[Tarefa](LISTUA-0001.md)\n',
      'brain/decisoes/INDEX.md': '[ADR](ADR-0001.md)\n',
      'brain/tarefas/LISTUA-0001.md': tarefa('LISTUA-0001'),
      'brain/decisoes/ADR-0001.md': '---\nid: ADR-0001\nstatus: aceita\n---\n# Decisão\n',
      ...alteracoes,
    };
    for (const [nome, conteudo] of Object.entries(arquivos)) {
      if (conteudo === null) continue;
      const arquivo = join(raiz, nome);
      mkdirSync(dirname(arquivo), { recursive: true });
      writeFileSync(arquivo, conteudo);
    }
    return validarBrain(raiz);
  } finally {
    rmSync(raiz, { recursive: true, force: true });
  }
}

const temErro = (alteracoes, mensagem) =>
  assert.ok(validar(alteracoes).erros.some((x) => x.includes(mensagem)));

test('Brain válido', () => assert.deepEqual(validar().erros, []));
test('Link inexistente', () => temErro({ 'brain/INDEX.md': '[x](ausente.md)' }, 'link local inválido'));
test('Link externo e âncora ignorados', () =>
  assert.deepEqual(validar({ 'brain/INDEX.md': '[x](https://example.com) [y](#secao)' }).erros, []));
test('Índice ausente', () => temErro({ 'brain/INDEX.md': null }, 'índice obrigatório ausente'));
test('YAML ausente', () => temErro({ 'brain/tarefas/LISTUA-0001.md': '# Tarefa' }, 'front matter YAML'));
test('ID divergente', () => temErro({ 'brain/tarefas/LISTUA-0001.md': tarefa('LISTUA-0002') }, 'ID inválido'));
test('Status inválido', () => temErro({ 'brain/tarefas/LISTUA-0001.md': tarefa('LISTUA-0001', [], 'feito') }, 'status inválido'));
test('Ciclo de dependências', () =>
  temErro(
    {
      'brain/tarefas/LISTUA-0001.md': tarefa('LISTUA-0001', ['LISTUA-0002']),
      'brain/tarefas/LISTUA-0002.md': tarefa('LISTUA-0002', ['LISTUA-0001']),
    },
    'ciclo de dependências',
  ));
test('Brain real do repositório é válido', () => {
  const res = validarBrain(process.cwd());
  assert.deepEqual(res.erros, []);
});
