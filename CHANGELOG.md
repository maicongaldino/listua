# Changelog — Listua

Todas as mudanças notáveis do **Listua** são registradas aqui seguindo [Semantic Versioning](https://semver.org/) e commits com Gitmoji + Conventional Commits.

## [v1.1.0] — 2026-12-29
- ✨ feat(mvp): adiciona criar lista, entrar por código, editar produto, filtros, finalizar compra e DELETE lista
- 🔖 feat(release): automatiza versionamento SemVer, CHANGELOG e preparo de PR para master
- ✨ feat(ux): adiciona animações de entrada, hápticos, empty state, Undo e acessibilidade
- 🐛 fix(backend): adiciona .dockerignore, endpoint PUT editar item e padroniza dart format
- 🔒 ci(cd): torna publicação em produção 100% manual com confirmação explícita
- 🚀 ci(cd): inclui deploy automático do Backend (.NET 10) no Northflank
- ♻️ ci(pipelines): simplifica workflows com nomes objetivos e remove etapas sem uso real
- 🚀 ci(pipelines): eleva CI/CD ao padrão csharp-cash com homologação, produção e gates estritos
- 🔧 chore(padroes): define .editorconfig, commits Gitmoji com body e template de PR
- test(e2e): adiciona suíte E2E oficial integration_test e driver Web no app Flutter
- feat(lote-3): adiciona persistência PWA (shared_preferences), Google OAuth Supabase e exclusão real LGPD na ProfileScreen
- refactor(backend): aplica 1 tipo por arquivo em todas as camadas e extrai Program.cs para Configurations/ e Endpoints/ (padrão csharp-cash)
- feat(lote-2): adiciona Supabase Realtime (WebSocket), DELETE/convite/LGPD no Flutter, deploy Cloudflare Pages e checklist
- feat(lote-1): ícones PWA oficiais Listua + endpoints DELETE item, GET convite, DELETE LGPD e testes xUnit/Moq
- feat(web-app): adiciona responsividade Desktop Web (barra lateral vidro), branding PWA Atlântico e build Flutter Web no CI
- feat(web): cria site público Atlântico (landing, convite WhatsApp e páginas legais LGPD) para Cloudflare Pages
- feat(supabase): integra JWT Auth, schema SQL/RLS/Realtime, Dockerfile e camada HTTP remota no Flutter (LISTUA-0005)
- feat(ui): adiciona micro-header compacto (perfil e tema) e navbar translúcida estilo Apple
- feat(ui): eleva acabamento Atlântico com aura oceânica, ProgressRing animado e presença pulsante ao vivo
- feat(auth): implementa Login Atlântico (Google, Apple iOS, E-mail OTP 6 dígitos) e Perfil Mínimo LGPD
- refactor(structure): renomeia mobile/ para app/ e define separação backend/ + app/ + web/
- docs(governance): define os 17 pontos de conformidade como critérios obrigatórios de aceite (DoD)
- feat(compliance): adiciona matriz LGPD/17 pontos, minutas legais e seção Privacidade & Legal no app
- style(theme): calibra Light Theme Atlântico para cinza azulado fosco sem branco puro
- refactor(mobile): adota arquitetura oficial MVVM do Flutter (docs.flutter.dev)
- chore: inicializa projeto Listua com Brain, Backend Clean Architecture e App Flutter Atlântico

## [v1.0.0] — 2026-12-29
- ✨ Identidade oficial **Listua** (*"Sua lista, feita junto."*) e tema **Atlântico** (Dark padrão + Light cinza suave sem `#FFFFFF`).
- ✨ App Flutter multiplataforma (Android, iOS e Web PWA responsivo) com micro-header compacto, navbar translúcida estilo Apple, Modo Planejamento, Modo Mercado com hápticos, Histórico, Empty State, Desfazer (`Undo`), acessibilidade WCAG e LGPD.
- ✨ Backend ASP.NET Core Minimal API (.NET 10) com Clean Architecture estrita, 1 tipo por arquivo, JWT Supabase, UseCases completos (incluindo `PUT` editar item e `DELETE` conta LGPD) e 20 testes xUnit/Moq/Integração.
- ✨ Schema PostgreSQL + RLS + Supabase Realtime + Storage (`item-photos`) e site público `web/` (landing, convite WhatsApp e páginas legais).
- 🚀 CI/CD completo com validação automática, homologação contínua em `develop` e produção manual em `master`.
