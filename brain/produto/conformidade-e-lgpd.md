# Conformidade Legal, LGPD e Acessibilidade (17 Pontos) — Listua

> **REGRA DE ACEITE OBRIGATÓRIA (Definition of Done / Gate de Release)**:
> Os **17 pontos abaixo são critérios obrigatórios de aceite** para toda nova feature, tela, formulário, landing page e publicação em produção do **Listua**. Nenhuma entrega pode ser homologada ou publicada nas lojas/web violando qualquer um destes critérios.

| # | Ponto | Status no Listua | Implementação / Ação |
|---|---|---|---|
| 1 | **Política de privacidade** | Em estruturação | Minuta em [docs/legal/politica-de-privacidade.md](../../docs/legal/politica-de-privacidade.md) e tela acessível em *Perfil → Privacidade & Legal*. |
| 2 | **Termos de serviço** | Em estruturação | Minuta em [docs/legal/termos-de-servico.md](../../docs/legal/termos-de-servico.md) e tela acessível no app. |
| 3 | **Aviso de cookies** | Planejado (Web) | Obrigatório na landing page (`listua.com.br`) e links web de convite; apenas cookies essenciais ativos por padrão. |
| 4 | **Política de reembolso** | Documentada | Minuta em [docs/legal/politica-de-cookies-e-reembolso.md](../../docs/legal/politica-de-cookies-e-reembolso.md) respeitando CDC Art. 49 (7 dias) + regras Apple/Google caso haja plano pago. |
| 5 | **Formulários na LGPD** | Diretriz ativa | Coleta com finalidade explícita, link para Política de Privacidade e consentimento nunca pré-marcado. |
| 6 | **Só dados necessários** | Implementado | Princípio da minimização: convidados entram por link sem obrigar cadastro; apenas nome/e-mail para contas autenticadas. |
| 7 | **Scripts de tracking** | Diretriz ativa | Zero trackers ou analytics invasivos no MVP; qualquer script futuro exigirá consentimento prévio explícito. |
| 8 | **Acessibilidade** | Implementado | TalkBack/VoiceOver, movimento reduzido, fontes escaláveis, alvos `>= 48dp` (`>= 68dp` no Modo Mercado). |
| 9 | **Alt nas imagens** | Implementado | `Semantics` / `semanticLabel` em ícones/imagens informativos e exclusão semântica em elementos puramente decorativos. |
| 10 | **Contraste corrigido** | Implementado | Paleta Atlântico WCAG AA/AAA no Dark Theme (`#0B1B2B`) e Light Theme cinza azulado fosco (`#DCE4EC`, zero branco puro). |
| 11 | **Navegação por teclado** | Implementado | Indicadores de foco visíveis nos botões/campos (`AtlanticTheme`) e ordem lógica de tabulação. |
| 12 | **Sem avaliações falsas** | Regra permanente | Proibido exibir depoimentos, notas ou contagens de usuários fictícias na loja ou site. |
| 13 | **Sem promessas falsas** | Regra permanente | Recursos futuros (código de barras, OCR de preço) são sinalizados claramente como em desenvolvimento, nunca prometidos como prontos. |
| 14 | **Copyright das imagens** | Implementado | Logotipo e SVGs 100% autorais (`assets/brand/`); ícones Material de licença aberta; fotos de produto enviadas pelo próprio usuário. |
| 15 | **Dados da empresa** | Pendente (humano) | Preencher razão social/titular, CNPJ/CPF (quando aplicável), endereço comercial e canal do Encarregado (DPO) antes do lançamento. |
| 16 | **Conformidade LGPD** | Em andamento | Fluxo de consulta, exportação e exclusão de conta/dados previsto no app e exigido pela Apple App Store e Google Play (`LISTUA-0006`). |
| 17 | **Riscos jurídicos** | Pendente (humano) | Pesquisa formal no e-INPI (NCL 9/42), aviso de que preços estimados são informativos e revisão jurídica das minutas antes da produção. |
