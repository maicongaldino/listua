---
id: LISTUA-0002
status: implementada
fase: fundacao
dependencias: [LISTUA-0001]
---
# LISTUA-0002 — Governança, Brain e validador automatizado

## Objetivo
Replicar o padrão de governança e `brain/` do `csharp-cash` adaptado para o Listua.

## Contexto
Garantir rastreabilidade, ADRs imutáveis e validação automatizada de links e metadados YAML.

## Dependências
[LISTUA-0001](LISTUA-0001.md).

## Escopo
`AGENTS.md`, `DESIGN.md`, `brain/`, `tools/brain/validate.mjs`, `tests/brain.test.mjs` e workflow de CI.

## Fora do escopo
Pipeline de CD em produção.

## Critérios de aceite
`node tools/brain/validate.mjs` e `node --test tests/brain.test.mjs` passando sem erros.

## Testes
Execução dos testes unitários do validador da Brain.

## Resultado
Implementada.

## Registro de continuidade
Manter a Brain atualizada a cada marco.
