---
id: LISTUA-0007
status: implementada
fase: experiencia
dependencias: [LISTUA-0003, LISTUA-0004, LISTUA-0006]
---
# LISTUA-0007 — Autenticação (Google, Apple iOS, E-mail OTP) e Perfil Mínimo LGPD

## Objetivo
Implementar a experiência completa de entrada (Google, Apple iOS, E-mail com código de 6 dígitos e convidado) e o gerenciamento de perfil mínimo (apelido + foto opcional) no `app/` e no `backend/`.

## Contexto
Especificação aprovada em [autenticacao/INDEX.md](../features/autenticacao/INDEX.md), alinhada ao princípio da minimização da LGPD.

## Dependências
[LISTUA-0003](LISTUA-0003.md), [LISTUA-0004](LISTUA-0004.md) e [LISTUA-0006](LISTUA-0006.md).

## Escopo
- Backend: `UserProfile` no Domain, UseCases `GetProfile` e `UpsertProfile` na Application, EF Core na Infrastructure, rotas `/api/v1/users/me` na Minimal API e testes xUnit.
- App Flutter: `AuthRepository` abstrato + local, `LoginViewModel`, `LoginScreen` Atlântico e edição de apelido/foto em `ProfileScreen`.

## Fora do escopo
Credenciais OAuth reais do Google/Apple e SMTP de produção no Supabase (cobertos na `LISTUA-0005`).

## Critérios de aceite
- [x] Critérios funcionais atendidos e validados por testes (`.NET` e Flutter).
- [x] Conformidade verificada com os **17 pontos obrigatórios** ([conformidade-e-lgpd.md](../produto/conformidade-e-lgpd.md)) — minimização de dados, links legais no login, contraste, foco de teclado e acessibilidade.

## Testes
`node tools/brain/validate.mjs`, `dotnet test backend/Listua.sln` e `cd app && flutter test`.

## Resultado
Implementada com sucesso.

## Registro de continuidade
Plug-in do `AuthRepositorySupabase` e JWT Bearer real na `LISTUA-0005`.
