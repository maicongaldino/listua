---
id: LISTUA-0005
status: planejada
fase: confiabilidade
dependencias: [LISTUA-0003, LISTUA-0004]
---
# LISTUA-0005 — Integração Supabase (Auth, PostgreSQL, Realtime, Storage) e Deploy

## Objetivo
Conectar o backend e o app Flutter ao Supabase em ambiente real e configurar deploy no Northflank e Cloudflare ([ADR-0004](../decisoes/ADR-0004.md)).

## Contexto
Infraestrutura definitiva planejada sem RabbitMQ no MVP.

## Dependências
[LISTUA-0003](LISTUA-0003.md) e [LISTUA-0004](LISTUA-0004.md).

## Escopo
Migrations PostgreSQL, validação JWT Supabase Auth, canais Supabase Realtime, upload de fotos no Supabase Storage e pipelines de deploy.

## Fora do escopo
Mensageria assíncrona dedicada.

## Critérios de aceite
Sincronização real entre dois dispositivos e deploy saudável em homologação.

## Testes
Testes de integração ponta a ponta com ambiente Supabase configurado.

## Resultado
Planejada.

## Registro de continuidade
Aguarda provisionamento das credenciais do projeto Supabase.
