# Padrões de Engenharia — Listua

- **C# / .NET**: Clean Architecture estrita (`Domain`, `Application`, `Infrastructure`, `API`, `Tests`), Minimal API com `Program.cs` enxuto + métodos de extensão em `Configurations/` e `Endpoints/`, **1 tipo por arquivo**, UseCases (`ICommand` / `IHandler` / `IResponse`), FluentValidation e testes com xUnit + Moq + FluentAssertions.
- **Flutter / Dart**: Arquitetura oficial MVVM (`docs.flutter.dev/app-architecture`) + E2E com `integration_test` — ver [Padrões Flutter](flutter.md).
- **Formatação, Commits (Gitmoji) e PRs**: `.editorconfig`, `dotnet format`, `dart format` (100 cols), Conventional Commits com Gitmoji + body explicativo e template oficial de PR — ver [Formatação, Commits e PRs](formatacao-e-git.md).
- **Brain**: Front matter YAML restrito em tarefas e ADRs, links Markdown relativos validados por `node tools/brain/validate.mjs`.
