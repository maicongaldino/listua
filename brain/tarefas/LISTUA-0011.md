---
id: LISTUA-0011
status: planejada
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
- [ ] Foto enviada aparece no item salvo no PostgreSQL e respeita limite de 5 MB e tipos permitidos.
- [ ] Leitor de código de barras preenche o código no produto sem travar em navegadores sem permissão de câmera.
- [ ] Conformidade verificada com os [17 pontos obrigatórios](../produto/conformidade-e-lgpd.md) (permissão explícita de câmera, aviso de responsabilidade sobre imagens).

## Testes
`node tools/brain/validate.mjs`, `dotnet test backend/Listua.sln`, `cd app && flutter test` e teste manual em mobile + desktop.

## Resultado
Pendente de implementação.

## Registro de continuidade
Executar após `LISTUA-0010`, `LISTUA-0008` e `LISTUA-0009`.
