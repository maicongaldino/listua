---
id: LISTUA-0009
status: implementada
fase: confiabilidade
dependencias: [LISTUA-0005, LISTUA-0010]
---
# LISTUA-0009 — Histórico de Compras Persistido no PostgreSQL e Duplicação Real

## Objetivo
Persistir no PostgreSQL as compras finalizadas no Modo Mercado e conectar a tela `/historico` do App PWA à API real para listar compras anteriores e duplicá-las em 1 toque sem perda de dados ao recarregar (`F5`).

## Contexto
Atualmente `ShoppingListRepositoryRemote.completeList` mantém o histórico apenas em memória local. Especificação em [colaboracao-e-pendencias/INDEX.md](../features/colaboracao-e-pendencias/INDEX.md).

## Dependências
[LISTUA-0005](LISTUA-0005.md) e [LISTUA-0010](LISTUA-0010.md).

## Escopo
- **SQL & Backend (Clean Architecture):**
  - Migration criando tabela `public.shopping_history` (ou `shopping_list_completions`) vinculada ao usuário/lista, com snapshot dos itens, valor total estimado e data UTC.
  - UseCases `CompleteShoppingList` (`POST /api/v1/lists/{listId}/complete`) e `GetShoppingHistory` (`GET /api/v1/history`).
  - Conectar duplicação ao endpoint real `POST /api/v1/lists/{listId}/duplicate` (ou `POST /api/v1/history/{historyId}/duplicate`).
- **App Flutter (`app/`):**
  - Atualizar `ListuaApiClient` e `ShoppingListRepositoryRemote` para carregar `/api/v1/history`, persistir conclusão real e duplicar via API com loading granular no botão.

## Fora do escopo
Relatórios financeiros avançados ou gráficos de inflação mensal.

## Critérios de aceite
- [x] Finalizar compra no Modo Mercado persiste o registro no PostgreSQL e sobrevive a `F5`/novo login.
- [x] Aba `/historico` exibe somente o histórico real do usuário autenticado.
- [x] Botão "Duplicar lista" cria uma lista nova real no PostgreSQL com os itens desmarcados.
- [x] Conformidade verificada com os [17 pontos obrigatórios](../produto/conformidade-e-lgpd.md).

## Testes
`node tools/brain/validate.mjs`, `node --test tests/brain.test.mjs`, `dotnet test backend/Listua.sln` e `cd app && flutter analyze && flutter test`.

## Resultado
Implementado no backend (`supabase/migrations/20261230000003_shopping_history.sql`, `ShoppingHistoryEntry`, `CompleteShoppingList`, `GetShoppingHistory`, `DuplicateFromHistory`, `HistoryEndpoints`) e no app Flutter (`ListuaApiClient`, `ShoppingListRepositoryRemote`, loading granular em `MarketScreen` e `HistoryScreen`).

## Registro de continuidade
Homologar em ambiente real (`homologacao`) e avançar para `LISTUA-0011` (Lote 4).
