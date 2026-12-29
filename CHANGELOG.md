# Changelog — Listua

Todas as mudanças notáveis do **Listua** são registradas aqui seguindo [Semantic Versioning](https://semver.org/) e commits com Gitmoji + Conventional Commits.

## [v1.0.0] — 2026-12-29
- ✨ Identidade oficial **Listua** (*"Sua lista, feita junto."*) e tema **Atlântico** (Dark padrão + Light cinza suave sem `#FFFFFF`).
- ✨ App Flutter multiplataforma (Android, iOS e Web PWA responsivo) com micro-header compacto, navbar translúcida estilo Apple, Modo Planejamento, Modo Mercado com hápticos, Histórico, Empty State, Desfazer (`Undo`), acessibilidade WCAG e LGPD.
- ✨ Backend ASP.NET Core Minimal API (.NET 10) com Clean Architecture estrita, 1 tipo por arquivo, JWT Supabase, UseCases completos (incluindo `PUT` editar item e `DELETE` conta LGPD) e 20 testes xUnit/Moq/Integração.
- ✨ Schema PostgreSQL + RLS + Supabase Realtime + Storage (`item-photos`) e site público `web/` (landing, convite WhatsApp e páginas legais).
- 🚀 CI/CD completo com validação automática, homologação contínua em `develop` e produção manual em `master`.
