# AGENTS.md — Listua

## Fonte de verdade
Antes de alterar arquitetura, produto, identidade visual ou tarefas, leia [`brain/INDEX.md`](brain/INDEX.md) e [`brain/AGENTS.md`](brain/AGENTS.md).

## Princípios de engenharia
- KISS, SOLID, DRY, YAGNI, Clean Code, segurança, performance (60 FPS no mobile), acessibilidade (TalkBack/VoiceOver, movimento reduzido) e portabilidade.
- **Backend (`backend/`)**: ASP.NET Core **Minimal API** com **Clean Architecture** estrita por camadas (`Listua.Domain`, `Listua.Application`, `Listua.Infrastructure`, `Listua.API`, `Listua.Tests`) e separação por **UseCases** (`Command`, `Handler`, `Response`) com abstrações em `Shared/UseCases/Abstractions` (`ICommand`, `IHandler`, `IResponse`).
- **Mobile (`mobile/`)**: Flutter + Dart com identidade visual **Atlântico** (Dark Theme padrão + Light Theme), foco em Modo Planejamento e Modo Mercado (uso com uma mão).
- **Infraestrutura e Dados**: Supabase Auth, PostgreSQL, Supabase Realtime (sem RabbitMQ no MVP), Supabase Storage, Cloudflare e Northflank.

## Validação obrigatória antes de integrar
1. `node tools/brain/validate.mjs`
2. `node --test tests/brain.test.mjs`
3. `dotnet test backend/Listua.sln`
4. `flutter analyze && flutter test` (em `mobile/`)

## Critérios obrigatórios de aceite (Definition of Done)
Nenhuma feature, tela, formulário, landing page ou release pode ser considerada pronta ou liberada para produção sem cumprir os **17 pontos obrigatórios de conformidade (LGPD, legal, acessibilidade e proteção jurídica)** documentados em [`brain/produto/conformidade-e-lgpd.md`](brain/produto/conformidade-e-lgpd.md).

## Convenções
- Português natural para documentação e negócio; inglês para termos técnicos e código consolidado.
- Nunca commitar segredos, chaves ou credenciais reais.
- Diferencie sempre o que está *planejado*, *implementado*, *integrado* e *homologado*.
