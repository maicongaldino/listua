---
id: LISTUA-0012
status: planejada
fase: experiencia
dependencias: [LISTUA-0008, LISTUA-0011]
---
# LISTUA-0012 — Convidado Web Avançado (+ Detalhes, Lightbox, Migrar Conta) e Site Institucional (OG WhatsApp + Código)

## Objetivo
Elevar a experiência do convidado em `web/convite/index.html` e melhorar a conversão do site institucional `web/index.html` com preview bonito no WhatsApp e entrada direta por código.

## Contexto
Especificação completa em [experiencia-avancada/INDEX.md](../features/experiencia-avancada/INDEX.md).

## Dependências
[LISTUA-0008](LISTUA-0008.md) e [LISTUA-0011](LISTUA-0011.md).

## Escopo
- Modal `+ Detalhes` no convite Web (nome, quantidade, unidade, preço estimado, observação) enviando `X-Share-Code`.
- Lightbox ao tocar na miniatura da foto do produto em `web/convite/index.html`.
- Botões **Entrar com conta** (leva ao PWA em `/convite/{code}`) e **Sair da lista** (limpa sessão local do convidado).
- Open Graph (`og:title`, `og:description`, `og:image`) para WhatsApp em `web/index.html` e `web/convite/index.html`.
- Caixa/botão **"Entrar com código de convite"** na home do site (`web/index.html`).

## Fora do escopo
Alteração de contratos da API backend (os endpoints já suportam quantidade, unidade, preço e observação).

## Critérios de aceite
- [ ] Convidado consegue adicionar item com quantidade, unidade e preço estimado no convite Web.
- [ ] Toque na miniatura abre a foto ampliada com fechamento por botão ou tecla ESC.
- [ ] Convidado consegue migrar para o PWA ou sair da lista em 1 clique.
- [ ] Links do site e de convite exibem metadados Open Graph Atlântico.
- [ ] Home do site permite digitar um código `LST-XXXXXX` e abrir `/convite/LST-XXXXXX`.
- [ ] Conformidade verificada com os [17 pontos obrigatórios](../produto/conformidade-e-lgpd.md).

## Testes
`node tools/brain/validate.mjs` e `node --test tests/brain.test.mjs`.

## Resultado
Pendente de implementação.

## Registro de continuidade
Iniciar imediatamente no Lote A.
