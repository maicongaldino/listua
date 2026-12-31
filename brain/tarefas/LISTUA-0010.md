---
id: LISTUA-0010
status: planejada
fase: confiabilidade
dependencias: [LISTUA-0005, LISTUA-0006]
---
# LISTUA-0010 — Isolamento Multiusuário de Listas, Participantes e Segurança RLS

## Objetivo
Garantir isolamento estrito de dados entre usuários no backend `.NET 10` e no PostgreSQL/Supabase, vinculando cada lista ao seu dono (`OwnerAuthUserId`) e aos seus participantes (`shopping_list_participants`) para que nenhum usuário veja ou exclua listas de terceiros.

## Contexto
Na auditoria de homologação identificou-se que `GET /api/v1/lists` retorna todas as listas da tabela sem filtro por usuário autenticado. Ver [colaboracao-e-pendencias/INDEX.md](../features/colaboracao-e-pendencias/INDEX.md).

## Dependências
[LISTUA-0005](LISTUA-0005.md) e [LISTUA-0006](LISTUA-0006.md).

## Escopo
- **Migration SQL idempotente:**
  - Adicionar coluna `"OwnerAuthUserId" varchar(128)` em `public.shopping_lists` (com índice).
  - Criar tabela `public.shopping_list_participants` (`Id`, `ShoppingListId`, `AuthUserId`, `DisplayName`, `Role`, `JoinedAtUtc`) com índice em `("ShoppingListId", "AuthUserId")` e habilitar Realtime.
  - Atualizar políticas RLS em `shopping_lists`, `shopping_items` e `shopping_list_participants`.
- **Backend Clean Architecture:**
  - `POST /api/v1/lists`: exigir usuário autenticado, gravar `OwnerAuthUserId` e inserir o dono em `shopping_list_participants` com `Role = 'owner'`.
  - `GET /api/v1/lists`: filtrar estritamente por listas onde `OwnerAuthUserId == authUserId` OU existe vínculo em `shopping_list_participants`.
  - `DELETE /api/v1/lists/{id}`: permitir exclusão apenas pelo dono (`403 Forbidden` para não-donos).
  - Testes de integração xUnit validando que Usuário A não vê nem exclui listas do Usuário B, e que Participante convidado vê/edita itens mas não exclui a lista.

## Fora do escopo
Papéis corporativos complexos (RBAC empresarial).

## Critérios de aceite
- [ ] Usuário A nunca vê listas privadas do Usuário B em `GET /api/v1/lists`.
- [ ] Participante convidado vê e colabora na lista compartilhada, mas recebe `403` ao tentar excluir a lista do dono.
- [ ] Exclusão de conta LGPD (`DELETE /api/v1/users/me`) remove ou desvincula dados do titular conforme [conformidade-e-lgpd.md](../produto/conformidade-e-lgpd.md).
- [ ] Todos os testes `.NET` e Flutter passando.

## Testes
`node tools/brain/validate.mjs`, `dotnet test backend/Listua.sln` e `cd app && flutter test`.

## Resultado
Pendente de implementação.

## Registro de continuidade
Prioridade máxima — desbloqueia `LISTUA-0008` e `LISTUA-0009` com segurança real.
