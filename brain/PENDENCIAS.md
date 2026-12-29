# Pendências — Listua

## Ações humanas / externas
- [ ] Confirmar disponibilidade comercial e registrar domínios `listua.com`, `listua.com.br` e `listua.app` em registrador oficial.
- [ ] Realizar pesquisa formal de anterioridade no portal e-INPI (classes NCL 9 e 42) antes do pedido de registro de marca.
- [ ] Verificar disponibilidade logada do identificador `@listua` no Instagram e demais redes.
- [ ] Provisionar projeto Supabase (Auth, PostgreSQL, Realtime e Storage), Cloudflare e Northflank para homologação.

## Evoluções planejadas pós-MVP
- **Leitura de EAN (código de barras) no Modo Mercado com marcação automática:** usar `mobile_scanner` (iOS/Android/Web HTTPS) para bipar o EAN de um produto no corredor, fazer match instantâneo pelo campo `Barcode` salvo na lista/histórico (ou consultar a API gratuita Open Food Facts + match por nome para EAN novo), marcar automaticamente como comprado com `HapticFeedback` e salvar o EAN para compras futuras (ou oferecer adicionar à lista em 1 toque).
- **Agrupamento por corredor/setor no Modo Mercado:** organizar itens por Hortifruti, Laticínios, Padaria, Açougue, Limpeza e Mercearia.
- Reconhecimento de preço por fotografia / OCR (slots visuais já preparados).
- Sugestões inteligentes alimentadas pelo histórico de compras.
