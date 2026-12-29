# Arquitetura — Listua

- **Backend (`backend/Listua.sln`)**: ASP.NET Core Minimal API com Clean Architecture estrita ([ADR-0002](../decisoes/ADR-0002.md)):
  - `Listua.Domain`: `Entities`, `ValueObjects`, `Interfaces`, `Services` (código puro).
  - `Listua.Application`: `<Feature>/UseCases/<Action>` (`Command`, `Handler`, `Response`) e `Shared/UseCases/Abstractions` (`ICommand`, `IHandler`, `IResponse`).
  - `Listua.Infrastructure`: `Data`, `Configurations`, `Repositories` (EF Core pronto para PostgreSQL/Supabase e InMemory local).
  - `Listua.API`: Minimal API, Swagger/OpenAPI e FluentValidation.
  - `Listua.Tests`: `UnitTests`, `IntegrationTests`, `TestHelpers` (xUnit, Moq, FluentAssertions).
- **App (`app/`)**: Flutter + Dart com arquitetura oficial MVVM (`docs.flutter.dev/app-architecture`), tema Atlântico e acessibilidade ([ADR-0003](../decisoes/ADR-0003.md)).
- **Web (`web/` — planejada)**: site institucional leve no Cloudflare Pages para SEO, páginas legais públicas obrigatórias nas lojas (Privacidade, Termos, Cookies) e abertura instantânea de links de convite do WhatsApp (sem duplicar as telas do app Flutter).
- **Infraestrutura**: Supabase Auth, PostgreSQL, Supabase Realtime (sem RabbitMQ no MVP — [ADR-0004](../decisoes/ADR-0004.md)), Supabase Storage, Cloudflare e Northflank.
