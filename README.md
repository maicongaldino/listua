# Listua

> **Sua lista, feita junto.**

Aplicativo de compras colaborativas com identidade visual **Atlântico**, estruturado no padrão de governança e `brain/` do `csharp-cash`, com **Backend ASP.NET Core Minimal API em Clean Architecture** e **Mobile Flutter + Dart**.

## Estrutura do Repositório

```text
listua/
├── assets/brand/        # Logotipos SVG (Dark/Light), símbolo compacto e ícone do app
├── backend/             # ASP.NET Core Minimal API + Clean Architecture (.NET 10)
│   ├── Listua.sln
│   ├── Listua.Domain/         # Entities, ValueObjects, Interfaces, Services
│   ├── Listua.Application/    # ShoppingLists/UseCases/* + Shared/UseCases/Abstractions
│   ├── Listua.Infrastructure/ # Data (EF Core), Configurations, Repositories
│   ├── Listua.API/            # Minimal API, Swagger, FluentValidation
│   └── Listua.Tests/          # UnitTests, IntegrationTests, TestHelpers (xUnit, Moq, FluentAssertions)
├── brain/               # Project Brain (ADRs, tarefas LISTUA-XXXX, produto, arquitetura, design system)
├── docs/                # Documentação de identidade visual e design-tokens.json
├── mobile/              # Aplicativo Flutter + Dart (Tema Atlântico Dark/Light + 7 telas)
├── tests/               # Testes automatizados do validador da Brain
└── tools/brain/         # Validador de links, IDs e YAML da Brain
```

## Como validar localmente

### 1. Brain
```bash
node tools/brain/validate.mjs
node --test tests/brain.test.mjs
```

### 2. Backend (.NET Minimal API + Clean Architecture)
```bash
dotnet build backend/Listua.sln
dotnet test backend/Listua.sln
dotnet run --project backend/Listua.API
```

### 3. Mobile (Flutter)
```bash
cd mobile
flutter pub get
flutter analyze --no-fatal-infos
flutter test
```

## Links úteis
- Governança e ponto de entrada: [`AGENTS.md`](AGENTS.md) e [`brain/INDEX.md`](brain/INDEX.md)
- Identidade visual Atlântico: [`DESIGN.md`](DESIGN.md) e [`docs/brand-identity.md`](docs/brand-identity.md)
