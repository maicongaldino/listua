# Formatação, Commits (Gitmoji) e Pull Requests — Listua

Este documento define os padrões obrigatórios de estilo de código, histórico Git e revisão de código do **Listua**.

---

## 1. Padrão de Formatação

A fonte única de verdade fica em [.editorconfig](../../.editorconfig).

| Stack | Indentação | Largura máxima | Ferramenta oficial |
|---|---|---|---|
| **Backend C# (.NET 10)** | 4 espaços | 120 caracteres | `dotnet format backend/Listua.sln` |
| **App Flutter / Dart** | 2 espaços | 100 caracteres (`analysis_options.yaml`) | `dart format lib test integration_test` |
| **Web (HTML/CSS/JS), YAML, JSON, SQL** | 2 espaços | — | EditorConfig + UTF-8 + LF |

### Regras de organização estrutural
- **Backend C#:** estritamente **1 tipo público por arquivo** (`Command`, `Response`, `Validator`, `Handler`, `Dto`, `Request` nunca ficam misturados no mesmo arquivo de regras de negócio). `Program.cs` permanece enxuto delegando para métodos de extensão em `Configurations/` e `Endpoints/`.
- **Flutter / Dart:** aspas simples (`prefer_single_quotes`), `const` sempre que possível e `child:` por último nos widgets.

---

## 2. Padrão de Commits (Gitmoji + Conventional Commits + Body)

Todo commit deve seguir o formato:

```text
<gitmoji> <tipo>(<escopo>): <resumo imperativo curto em português>

<body opcional (recomendado em mudanças médias/grandes) explicando:
- o porquê da mudança;
- decisões técnicas relevantes;
- impactos em API, banco, UI ou testes.>
```

### Tabela oficial de Gitmoji + Tipo

| Gitmoji | Tipo | Quando usar |
|---|---|---|
| ✨ | `feat` | Nova funcionalidade de produto |
| 🐛 | `fix` | Correção de bug ou regressão |
| ♻️ | `refactor` | Refatoração estrutural sem alterar comportamento |
| 🎨 | `style` | Formatação, estilo visual, tokens Atlântico ou ajustes de layout |
| ✅ | `test` | Adição ou melhoria de testes (unitários, integração, E2E) |
| 📝 | `docs` | Documentação, Brain, ADRs, checklists e minutas legais |
| 🔧 | `chore` | Configurações (`.editorconfig`, dependências, scripts, CI) |
| 🚀 | `ci` | Pipelines de deploy, GitHub Actions, Cloudflare e Docker |
| 🔒 | `security` | Autenticação JWT, RLS, LGPD e cabeçalhos de segurança |
| ⚡ | `perf` | Otimizações de desempenho (60 FPS, bundle, queries) |
| ♿ | `a11y` | Melhorias de acessibilidade (WCAG, Semantics, movimento reduzido) |

### Exemplo real com Body
```text
♻️ refactor(backend): extrai Program.cs para Configurations e Endpoints

Separa a configuração de CORS, autenticação JWT do Supabase e registro de
UseCases em métodos de extensão (seguindo o padrão do csharp-cash) e aplica
a regra estrita de 1 tipo por arquivo em todas as camadas da Clean Architecture.

- Program.cs reduzido de 306 para 33 linhas
- Contratos HTTP isolados em Listua.API/Endpoints/Contracts/
- 19/19 testes xUnit/Moq aprovados
```

---

## 3. Padrão de Pull Requests

Todo PR deve preencher o template oficial em [.github/pull_request_template.md](../../.github/pull_request_template.md) contendo:
1. **Resumo claro** do problema resolvido e da solução adotada.
2. **Referência** à tarefa (`LISTUA-XXXX`) ou ADR na Brain.
3. **Passo a passo reproduzível de teste** (comandos executados e cenários manuais).
4. **Evidências visuais** (print/GIF nos temas Dark e Light) sempre que houver mudança de interface.
5. **Checklist de qualidade e LGPD** verificado antes do merge.
