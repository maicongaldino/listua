# Padrões Flutter — Listua (Guia Oficial `docs.flutter.dev/app-architecture`)

O aplicativo mobile (`mobile/`) segue estritamente as recomendações oficiais do time do Flutter (**MVVM + Repository/Service + Command + Result + Unidirectional Data Flow**):

## Estrutura de Pastas Oficial
- `lib/config/dependencies.dart`: composição e injeção de dependências por ambiente.
- `lib/data/services/`: serviços stateless (API HTTP, Supabase, armazenamento local).
- `lib/data/repositories/<entidade>/`: repositórios abstratos (Single Source of Truth) + implementações (`_local.dart` / `_remote.dart`).
- `lib/domain/models/`: modelos imutáveis (`@immutable`) compartilhados entre Data e UI.
- `lib/routing/routes.dart`: rotas centralizadas.
- `lib/ui/core/themes/`: paleta Atlântico, `ThemeData` Dark/Light e utilitários de motion 60 FPS.
- `lib/ui/core/ui/`: componentes compartilhados da marca (evitando pastas genéricas `/widgets`).
- `lib/ui/<feature>/view_models/` e `lib/ui/<feature>/widgets/`: pares 1:1 de ViewModel (`ChangeNotifier`) e View (widget declarativo sem lógica de negócio).
- `lib/utils/command.dart` e `lib/utils/result.dart`: padrões oficiais `Command0`/`Command1` e `Result<T>` (`Ok`/`Error`).
- `testing/fakes/`: fakes reutilizáveis para testes unitários.
- `test/`: estrutura espelhada de `lib/` cobrindo Data, ViewModels e Widgets.

## Regras de Ouro
1. **Fluxo unidirecional (UDF)**: dados fluem apenas `Service -> Repository -> ViewModel -> View`.
2. **Views sem lógica de negócio**: widgets apenas renderizam UI state e executam `Command`s do ViewModel.
3. **Repositórios privados nos ViewModels**: nenhuma View acessa a camada `data/` diretamente.
4. **Acessibilidade e 60 FPS**: `Semantics` em todos os controles, alvos `>= 48dp` (`>= 68dp` no Modo Mercado) e respeito a `MediaQuery.disableAnimations`.
