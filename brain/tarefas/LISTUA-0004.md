---
id: LISTUA-0004
status: implementada
fase: experiencia
dependencias: [LISTUA-0001, LISTUA-0003]
---
# LISTUA-0004 — Aplicativo Flutter Listua com experiência Atlântico

## Objetivo
Implementar o app Flutter (`mobile/`) com identidade visual Atlântico, animações 60 FPS, acessibilidade e todas as 7 experiências principais ([ADR-0003](../decisoes/ADR-0003.md)).

## Contexto
Entregar experiência comercial fluida para Modo Planejamento e Modo Mercado (uso com uma mão).

## Dependências
[LISTUA-0001](LISTUA-0001.md) e [LISTUA-0003](LISTUA-0003.md).

## Escopo
Tema Dark (padrão) + Light, logo vetorial nativo, Listas, Detalhes, Modo Mercado, Adicionar Produto (pronto para código de barras/OCR), Colaboração WhatsApp/link, Histórico com duplicação e Perfil/Acessibilidade.

## Fora do escopo
OCR/IA real para leitura de preços e publicação nas lojas.

## Critérios de aceite
`flutter analyze` sem erros e `flutter test` passando 100%.

## Testes
Testes de widget e fluxo cobrindo tema, marcação de itens, Modo Mercado e acessibilidade.

## Resultado
Implementada com sucesso.

## Registro de continuidade
Conectar cliente HTTP/Supabase Realtime na `LISTUA-0005`.
