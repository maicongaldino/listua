---
id: LISTUA-0014
status: implementada
fase: confiabilidade
dependencias: [LISTUA-0008, LISTUA-0013]
---
# LISTUA-0014 — App PWA: Fila Offline Resiliente de Checks e Experiência Nativa PWA (Manifest + Install Banner)

## Objetivo
Garantir que o usuário consiga marcar itens mesmo sem sinal dentro do supermercado (sincronizando automaticamente ao voltar online) e oferecer instalação nativa do PWA com ícones e tema Atlântico.

## Contexto
Especificação completa em [experiencia-avancada/INDEX.md](../features/experiencia-avancada/INDEX.md).

## Dependências
[LISTUA-0008](LISTUA-0008.md) e [LISTUA-0013](LISTUA-0013.md).

## Escopo
- Fila local de checks pendentes (`OfflineToggleQueue` persistida em `LocalStorageService`) em `ShoppingListRepositoryRemote`, com reenvio automático em `refresh()` e indicador discreto de pendências offline na UI.
- Atualização de `app/web/manifest.json` e `app/web/index.html` com nome oficial **Listua**, cores Atlântico (`#0D1B2A`), `display: "standalone"` e suporte ao banner discreto **"Adicionar à tela inicial"** (`beforeinstallprompt`).

## Fora do escopo
Sincronização CRDT completa de edição de texto offline.

## Critérios de aceite
- [x] Se a API estiver inacessível (erro de rede), o check é mantido localmente na fila persistida e reenviado automaticamente no próximo `refresh()`.
- [x] Erros de permissão (`HTTP 403`) não ficam presos em retry infinito e fazem rollback limpo.
- [x] `app/web/manifest.json` reflete o branding **Listua** e tema Atlântico.
- [x] Banner de instalação PWA aparece apenas quando o navegador suporta instalação e pode ser dispensado.
- [x] Conformidade verificada com os [17 pontos obrigatórios](../produto/conformidade-e-lgpd.md).

## Testes
`node tools/brain/validate.mjs`, `node --test tests/brain.test.mjs` e `cd app && flutter analyze && flutter test`.

## Resultado
Implementado em `OfflineToggleQueue`, `ShoppingListRepositoryRemote`, `MarketScreen`, `app/web/manifest.json` e `app/web/index.html`.

## Registro de continuidade
Todos os lotes (`LISTUA-0012`, `LISTUA-0013` e `LISTUA-0014`) implementados e integrados em `develop`.
