---
id: LISTUA-0008
status: implementada
fase: experiencia
dependencias: [LISTUA-0005, LISTUA-0010]
---
# LISTUA-0008 — Convite Real (Web + PWA), Participantes da Lista e Notificação Curta In-List

## Objetivo
Substituir o convite mockado em `web/convite/index.html` por integração real com a `Listua.API`, preservar o código de convite no App PWA mesmo quando deslogado, exibir a lista real de participantes em cada lista e disparar uma **notificação curta in-list** para os participantes sempre que o dono adicionar um produto a uma lista compartilhada.

## Contexto
Especificação detalhada em [colaboracao-e-pendencias/INDEX.md](../features/colaboracao-e-pendencias/INDEX.md).

## Dependências
[LISTUA-0005](LISTUA-0005.md) e [LISTUA-0010](LISTUA-0010.md).

## Escopo
- **Backend & SQL:**
  - Registrar participantes reais da lista (`shopping_list_participants`: `Id`, `ShoppingListId`, `AuthUserId`, `DisplayName`, `Role`, `JoinedAtUtc`).
  - Endpoint `POST /api/v1/lists/invite/{shareCode}/join` para registrar convidado/participante por apelido (sem exigir conta).
  - Retornar `participants` no contrato de `GET /api/v1/lists` e `GET /api/v1/lists/invite/{shareCode}`.
  - Registrar `AddedBy` (e `IsOwnerAction`) ao adicionar item (`POST /api/v1/lists/{id}/items`) para identificar quando o dono adicionou o produto.
- **Site (`web/convite/index.html`):**
  - Remover 100% dos itens mockados e consumir a API real (`GET /invite/{code}`, `POST /join`, `PATCH /toggle`, `POST /items`), com resolução dinâmica da URL da API por ambiente.
- **App Flutter (`app/`):**
  - Preservar código `/convite/:code` e `/?convite=CODE` ao passar pelo `/login` e abrir `/lista/:id` após autenticar.
  - Exibir lista/sheet de **Participantes** acessível no cabeçalho da lista (`/lista/:id`) e no modal de compartilhamento.
  - Exibir **notificação curta in-list** (banner discreto no topo da lista com auto-ocultação e `Semantics(liveRegion: true)`) para os participantes quando o dono adicionar um produto via Supabase Realtime.

## Fora do escopo
Push notifications nativas em segundo plano (FCM/APNs) fora do aplicativo aberto.

## Critérios de aceite
- [x] `web/convite/<CODIGO>` carrega lista real do PostgreSQL, permite entrada só com apelido e persiste marcações/adições no banco.
- [x] `/convite/<CODIGO>` no PWA preserva o código quando o usuário não está logado e abre a lista após login.
- [x] Lista de participantes exibe dono e convidados reais com atualização ao vivo.
- [x] Quando o dono adiciona um produto em uma lista com participantes, os participantes recebem notificação curta dentro da própria lista (sem travar a tela e respeitando movimento reduzido).
- [x] Conformidade verificada com os [17 pontos obrigatórios](../produto/conformidade-e-lgpd.md).

## Testes
`node tools/brain/validate.mjs`, `node --test tests/brain.test.mjs`, `dotnet test backend/Listua.sln`, `cd app && flutter test` e teste ao vivo com 2 sessões (dono + participante) em homologação.

## Resultado
Implementada com sucesso no Lote 2 (`web/convite/index.html` 100% real sem mocks, preservação de `/convite/:code` no `go_router`, modal de Participantes reais e notificação curta in-list via Realtime quando o dono adiciona produto).

## Registro de continuidade
Aguardando aprovação para iniciar implementação após `LISTUA-0010` (ou em conjunto na mesma migration SQL).
