---
id: LISTUA-0011
status: em_andamento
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
- [ ] Botão "Continuar com Google" autentica conta Google real e sincroniza perfil na API.
- [x] Foto enviada aparece no item salvo no PostgreSQL e respeita limite de 5 MB e tipos permitidos.
- [x] Leitor de código de barras preenche o código no produto sem travar em navegadores sem permissão de câmera.
- [x] Conformidade verificada com os [17 pontos obrigatórios](../produto/conformidade-e-lgpd.md) (permissão explícita de câmera, aviso de responsabilidade sobre imagens).

## Testes
`node tools/brain/validate.mjs`, `node --test tests/brain.test.mjs`, `dotnet test backend/Listua.sln`, `cd app && flutter test` e teste manual em mobile + desktop.

## Resultado
Upload real de fotos no bucket `item-photos` (com políticas RLS na migration 4, validação <= 5 MB e JPG/PNG/WebP, miniaturas na lista e Modo Mercado e limpeza ao excluir item) e entrada/busca de código de barras EAN/UPC implementados. Resta ativar o provider Google OAuth (Client ID/Secret do Google Cloud Console) no painel do Supabase.

## Registro de continuidade
Configurar Google Cloud OAuth Client ID/Secret e habilitar o provider Google no Supabase Auth.
