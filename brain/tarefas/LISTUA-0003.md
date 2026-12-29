---
id: LISTUA-0003
status: implementada
fase: fundacao
dependencias: [LISTUA-0002]
---
# LISTUA-0003 — Backend ASP.NET Core Minimal API com Clean Architecture

## Objetivo
Implementar a solução `backend/Listua.sln` seguindo à risca Clean Architecture + Minimal API + UseCases ([ADR-0002](../decisoes/ADR-0002.md)).

## Contexto
Separar Domain, Application (UseCases + Shared/UseCases/Abstractions), Infrastructure (EF Core), API (Minimal API + Swagger + FluentValidation) e Tests (xUnit + Moq + FluentAssertions).

## Dependências
[LISTUA-0002](LISTUA-0002.md).

## Escopo
Entidades, Value Objects, serviços de domínio, casos de uso de criação/listagem/adição/toggle/duplicação de listas, EF Core DbContext, repositórios, rotas Minimal API e testes unitários/integração.

## Fora do escopo
Provisionamento de credenciais de produção no Supabase.

## Critérios de aceite
`dotnet build backend/Listua.sln` e `dotnet test backend/Listua.sln` passando 100%.

## Testes
xUnit (UnitTests + IntegrationTests com WebApplicationFactory).

## Resultado
Implementada com sucesso.

## Registro de continuidade
Pronta para receber string de conexão PostgreSQL/Supabase na `LISTUA-0005`.
