---
id: LISTUA-0013
status: planejada
fase: experiencia
dependencias: [LISTUA-0008, LISTUA-0011]
---
# LISTUA-0013 — App PWA: Indicador de Orçamento, Zoom de Foto e Busca Rápida em Listas

## Objetivo
Adicionar feedback visual de orçamento na cesta, visualização ampliada de fotos de produtos e busca rápida dentro das listas no App Flutter (`app/`).

## Contexto
Especificação completa em [experiencia-avancada/INDEX.md](../features/experiencia-avancada/INDEX.md).

## Dependências
[LISTUA-0008](LISTUA-0008.md) e [LISTUA-0011](LISTUA-0011.md).

## Escopo
- Indicador visual de orçamento (`budget`) em `ListDetailScreen` e `MarketScreen` com cores semânticas (normal, alerta ≥ 85%, excedido > 100%).
- Lightbox com `InteractiveViewer` ao tocar na miniatura da foto do produto em `ListDetailScreen` e `MarketScreen`.
- Campo de busca rápida na `ListDetailScreen` para filtrar itens por nome ou observação em tempo real.

## Fora do escopo
Gráficos históricos de orçamento mensal.

## Critérios de aceite
- [ ] Listas com `budget` definido exibem barra de consumo em tempo real em `ListDetailScreen` e `MarketScreen`.
- [ ] Tocar na miniatura da foto abre o modal de zoom sem marcar/desmarcar o item acidentalmente.
- [ ] Busca rápida filtra itens instantaneamente sem lag e permite limpar com 1 toque.
- [ ] Conformidade verificada com os [17 pontos obrigatórios](../produto/conformidade-e-lgpd.md).

## Testes
`node tools/brain/validate.mjs`, `node --test tests/brain.test.mjs` e `cd app && flutter analyze && flutter test`.

## Resultado
Pendente de implementação.

## Registro de continuidade
Executar no Lote B após `LISTUA-0012`.
