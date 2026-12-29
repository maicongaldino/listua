---
id: LISTUA-0005
status: em_andamento
fase: confiabilidade
dependencias: [LISTUA-0003, LISTUA-0004]
---
# LISTUA-0005 — Integração Supabase (Auth, PostgreSQL, Realtime, Storage) e Deploy

## Objetivo
Conectar o backend e o app Flutter ao Supabase em ambiente real e configurar deploy no Northflank e Cloudflare ([ADR-0004](../decisoes/ADR-0004.md)).

## Contexto
Infraestrutura definitiva planejada sem RabbitMQ no MVP.

## Dependências
[LISTUA-0003](LISTUA-0003.md) e [LISTUA-0004](LISTUA-0004.md).

## Escopo
Migrations PostgreSQL, validação JWT Supabase Auth, canais Supabase Realtime, upload de fotos no Supabase Storage e pipelines de deploy.

## Fora do escopo
Mensageria assíncrona dedicada.

## Critérios de aceite
Sincronização real entre dois dispositivos e deploy saudável em homologação.

## Testes
- `SupabaseJwtAuthTests` (.NET): validação HS256 JWT do Supabase, bloqueio de assinatura inválida e diagnóstico `/health`.
- `listua_api_client_test.dart` (Flutter): fluxo Email OTP (`/auth/v1/otp` → `/auth/v1/verify` → `PUT /api/v1/users/me` com `Bearer`) e rollback otimista em `ShoppingListRepositoryRemote`.

## Resultado
Camada completa de integração pronta no código:
- Backend: validação JWT Bearer HS256 do Supabase + CORS + `backend/Dockerfile` (.NET 10) + `backend/.env.example`.
- Supabase: schema SQL + RLS + publicação `supabase_realtime` + bucket `item-photos` em `supabase/migrations/20261229000001_initial_listua_schema.sql` e guia `supabase/README.md`.
- Flutter: `AppEnvironment`, `ListuaApiClient`, `AuthRepositoryRemote`, `ShoppingListRepositoryRemote` e `AppDependencies.fromEnvironment()`.

## Registro de continuidade
Código e testes concluídos; pendente apenas informar as credenciais reais do projeto Supabase (`SUPABASE_URL`, `SUPABASE_ANON_KEY`, `Supabase__JwtSecret`, `ConnectionStrings__DefaultConnection`) e publicar no Northflank/Cloudflare.
