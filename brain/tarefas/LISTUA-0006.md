---
id: LISTUA-0006
status: em_andamento
fase: confiabilidade
dependencias: [LISTUA-0004]
---
# LISTUA-0006 — Conformidade LGPD, Termos Legais, Exclusão de Conta e Acessibilidade Completa

## Objetivo
Garantir aderência desde a fundação aos 17 pontos de conformidade legal, LGPD, acessibilidade e mitigação de riscos jurídicos documentados em [conformidade-e-lgpd.md](../produto/conformidade-e-lgpd.md).

## Contexto
Requisitos obrigatórios tanto pela LGPD (Lei nº 13.709/2018) quanto pelas diretrizes de publicação da Apple App Store e Google Play.

## Dependências
[LISTUA-0004](LISTUA-0004.md).

## Escopo
Minutas legais em `docs/legal/`, seção *Privacidade & Legal* no app Flutter (incluindo fluxo de direitos LGPD / exclusão de conta) e reforço de foco de teclado no `AtlanticTheme`.

## Fora do escopo
Assessoria jurídica formal e emissão de CNPJ (ação humana antes do lançamento comercial).

## Critérios de aceite
Minutas criadas, acesso in-app funcionando, foco de teclado configurado e testes/validador passando.

## Testes
`node tools/brain/validate.mjs` e `flutter test` cobrindo abertura da seção Privacidade & Legal.

## Resultado
Em andamento (fundação no app e minutas criadas; aguarda revisão jurídica e integração backend na `LISTUA-0005`).

## Registro de continuidade
Conectar endpoint real de exportação e exclusão definitiva de conta ao Supabase Auth/PostgreSQL na `LISTUA-0005`.
