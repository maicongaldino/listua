---
id: LISTUA-0011
status: implementada
fase: experiencia
dependencias: [LISTUA-0005, LISTUA-0007]
---
# LISTUA-0011 — Login com Google OAuth, Upload de Foto (Storage) e Leitor de Código de Barras

## Objetivo
Concluir a ativação real do Login com Google e substituir os placeholders de **Foto / Preço** e **Código de barras** no modal de produto por integrações funcionais usando Supabase Storage (`item-photos`) e câmera.

## Contexto
Especificação em [colaboracao-e-pendencias/INDEX.md](../features/colaboracao-e-pendencias/INDEX.md).

## Dependências
[LISTUA-0005](LISTUA-0005.md) e [LISTUA-0007](LISTUA-0007.md).

## Escopo
- **Login com Google OAuth:**
  - Configurar OAuth Client ID/Secret no Google Cloud Console (Authorized Redirect URI do Supabase) e habilitar o provider no painel do Supabase.
  - Validar retorno completo OAuth no PWA (`https://homologacao.listua-app.pages.dev`) até `/listas`.
- **Upload real de Foto do Produto:**
  - Seleção/captura de imagem no modal `Adicionar produto` (limite 5 MB, JPEG/PNG/WebP), upload para o bucket `item-photos` do Supabase Storage e salvamento de `PhotoUrl` no item.
  - Exibição de miniatura no item da lista/Modo Mercado e exclusão da foto ao remover o item.
- **Leitor de Código de Barras:**
  - Integração de leitura de código de barras (EAN-13 / UPC) via câmera com fallback manual para preencher o campo `Barcode` (e busca de nome se aplicável).

## Fora do escopo
OCR pago de nota fiscal completa ou integração com APIs proprietárias de supermercados.

## Critérios de aceite
- [x] Botão "Continuar com Google" autentica conta Google real e sincroniza perfil na API.
- [x] Foto enviada aparece no item salvo no PostgreSQL e respeita limite de 5 MB e tipos permitidos.
- [x] Leitor de código de barras preenche o código no produto sem travar em navegadores sem permissão de câmera.
- [x] Conformidade verificada com os [17 pontos obrigatórios](../produto/conformidade-e-lgpd.md) (permissão explícita de câmera, aviso de responsabilidade sobre imagens).

## Testes
`node tools/brain/validate.mjs`, `node --test tests/brain.test.mjs`, `dotnet test backend/Listua.sln`, `cd app && flutter test` e verificação em homologação (`homologacao.listua-app.pages.dev/login`).

## Resultado
Google OAuth configurado no Google Cloud (`Listua Web`) e habilitado no Supabase Auth (redirecionamento para `accounts.google.com` verificado em homologação), upload real de fotos no bucket `item-photos` (políticas RLS na migration 4, validação <= 5 MB e JPG/PNG/WebP, miniaturas na lista e Modo Mercado e limpeza ao excluir item) e código de barras EAN/UPC com busca no Open Food Facts implementados.

## Registro de continuidade
Homologação completa de todos os lotes (`LISTUA-0008` a `LISTUA-0011`) pronta para testes finais do usuário antes de eventual promoção manual para `master`/produção.
