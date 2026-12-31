# Colaboração Real, Participantes, Histórico e Isolamento — Listua

> **Estado:** `planejado` (especificação canônica antes da implementação).

Este documento consolida todos os pontos identificados na auditoria de homologação para eliminar os últimos comportamentos mockados/em memória e entregar colaboração real de ponta a ponta entre `web/`, `app/`, `backend/` e `supabase/`.

---

## 1. Convite Real (Web + App PWA)
- **Problema atual:** `web/convite/index.html` usa uma lista mockada em JavaScript; no App PWA (`app/`), abrir `/convite/:code` ou `/?convite=CODE` estando deslogado redireciona para `/login` descartando o código.
- **Comportamento esperado:**
  - `web/convite/index.html` consulta a API real (`GET /api/v1/lists/invite/{shareCode}`), respeitando o ambiente (homologação vs produção).
  - Convidado informa apenas o **apelido** (minimização LGPD — sem exigir conta), registra-se como participante da lista e consegue marcar/desmarcar itens (`PATCH /api/v1/lists/{id}/items/{itemId}/toggle`) e adicionar itens (`POST /api/v1/lists/{id}/items`) em tempo real.
  - Caso o código não exista, exibe estado amigável de convite inválido/expirado.
  - No App PWA, o código de convite fica preservado durante o fluxo de `/login` (ou entrada como convidado) e, ao autenticar, o app chama `joinByShareCode(code)` e abre diretamente `/lista/:id`.

## 2. Participantes da Lista e Notificação Curta In-List
- **Lista de Participantes visível:**
  - Na tela de detalhes da lista (`/lista/:id`), no Modo Mercado (`/mercado`) e no modal de compartilhamento, exibir a lista real de participantes (dono + convidados/colaboradores vinculados, com iniciais, apelido e papel `Dono` / `Participante`).
  - Persistir participantes na tabela `public.shopping_list_participants` (com `ShoppingListId`, `AuthUserId` opcional, `DisplayName`, `Role`, `JoinedAtUtc`, `LastSeenAtUtc`) para que a lista de participantes seja 100% real e compartilhada entre todos os dispositivos.
- **Notificação curta in-list quando o dono adiciona produto:**
  - **Regra de negócio:** quando o **dono da lista** adicionar um novo produto a uma lista que **já possua participantes** (`participantsCount > 1`), todos os demais participantes que estiverem naquela lista devem receber uma **notificação curta dentro da própria lista** (banner/pill discreto no topo da lista com animação suave e auto-ocultação em ~4s, respeitando `prefers-reduced-motion` e acessibilidade `liveRegion`, ex.: *"Maicon adicionou 'Azeite extravirgem' agora"*).
  - **Entrega técnica:** via **Supabase Realtime** (evento `INSERT` em `public.shopping_items`, sem adicionar RabbitMQ), filtrando eventos onde o autor (`AddedBy` / dono) difere do participante local e a lista possui mais de 1 participante.

## 3. Histórico Real Persistido no PostgreSQL
- **Problema atual:** `completeList()` em `ShoppingListRepositoryRemote` salva apenas em memória (`_history`), perdendo os dados no `F5`.
- **Comportamento esperado:**
  - Novo endpoint `POST /api/v1/lists/{listId}/complete` e `GET /api/v1/history` (ou `shopping_list_completions` / snapshot JSON/relacional no PostgreSQL).
  - Ao finalizar uma lista no Modo Mercado, o registro (título, data UTC, total estimado comprado, quantidade de itens e snapshot dos produtos) é persistido no PostgreSQL.
  - A aba `/historico` consulta os registros reais do banco e **Duplicar em 1 toque** chama o endpoint real `POST /api/v1/lists/{id}/duplicate` (ou cria nova lista a partir do snapshot no backend).

## 4. Isolamento Multiusuário e Segurança (LGPD)
- **Problema atual:** `GET /api/v1/lists` retorna todas as listas da tabela `shopping_lists` para qualquer usuário autenticado.
- **Comportamento esperado:**
  - Adicionar `OwnerAuthUserId` em `public.shopping_lists` e vincular colaboradores via `public.shopping_list_participants`.
  - `GET /api/v1/lists` retorna **apenas** listas onde o usuário autenticado (`sub` do JWT) é o dono **ou** participante.
  - Apenas o dono pode excluir a lista (`DELETE /api/v1/lists/{id}`); participantes podem sair da lista, adicionar e marcar itens.
  - Políticas RLS no Supabase alinhadas ao isolamento por dono/participante.

## 5. Ativações e Recursos de Próxima Etapa
- **Login com Google OAuth:** cadastrar OAuth Client ID/Secret no Google Cloud Console (redirect `https://<ref>.supabase.co/auth/v1/callback`) e ativar o provider em **Supabase → Authentication → Providers → Google** (o app já redireciona automaticamente).
- **Foto do produto (Supabase Storage `item-photos`):** selecionar/enviar imagem opcional (máx. 5 MB, JPEG/PNG/WebP) no modal `Adicionar produto`, salvar `PhotoUrl` no item e exibir miniatura com fallback acessível.
- **Leitor de código de barras:** leitura via câmera no mobile/PWA compatível para preencher rapidamente nome/código (`Barcode`) do produto.

---

## Rastreabilidade nas Tarefas
- [LISTUA-0008](../../tarefas/LISTUA-0008.md) — Convite Real, Participantes da Lista e Notificação Curta In-List
- [LISTUA-0009](../../tarefas/LISTUA-0009.md) — Histórico de Compras Persistido no PostgreSQL e Duplicação Real
- [LISTUA-0010](../../tarefas/LISTUA-0010.md) — Isolamento Multiusuário de Listas, Participantes e Segurança RLS
- [LISTUA-0011](../../tarefas/LISTUA-0011.md) — Login com Google OAuth, Upload de Foto e Leitor de Código de Barras

## Gate Obrigatório
Todas as tarefas acima devem cumprir integralmente os [17 pontos obrigatórios de conformidade LGPD, Legal e Acessibilidade](../../produto/conformidade-e-lgpd.md).
