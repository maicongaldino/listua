# Changelog — Listua

Todas as mudanças relevantes do projeto são documentadas neste arquivo.

## [Unreleased]
### Added
- Definição da marca oficial **Listua** e identidade visual **Atlântico** (Dark Theme padrão + Light Theme, assets SVG e tokens).
- Estrutura `brain/` com governança, ADRs, tarefas (`LISTUA-0001` a `LISTUA-0005`) e validador automatizado (`tools/brain/validate.mjs`).
- Backend ASP.NET Core Minimal API em Clean Architecture (`Listua.Domain`, `Listua.Application`, `Listua.Infrastructure`, `Listua.API`, `Listua.Tests`).
- Aplicativo Flutter (`mobile/`) com todas as 7 experiências principais, microinterações 60 FPS e acessibilidade.
