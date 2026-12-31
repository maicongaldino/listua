# Experiência Avançada — Convidado Web, App PWA e Site Institucional

## Contexto
Após a conclusão dos lotes de colaboração real, histórico persistido, mídia/código de barras e blindagem de segurança (`LISTUA-0008` a `LISTUA-0011`), esta especificação consolida os próximos refinamentos de experiência para o uso real no supermercado e compartilhamento via WhatsApp.

## Escopo por Lote

### Lote A — Convidado Web Avançado & Site Institucional ([LISTUA-0012](../../tarefas/LISTUA-0012.md))
- **Convidado (`web/convite/index.html`)**:
  - Modal **+ Detalhes** permitindo adicionar produto com quantidade, unidade (`un`, `kg`, `g`, `L`, `ml`, `pct`, `cx`, `dz`), preço estimado e observação.
  - **Lightbox de foto**: toque na miniatura do item amplia a imagem com fundo translúcido e fechamento em 1 toque/ESC.
  - **Botão "Entrar com conta / Sair da lista"**: permite migrar para o PWA mantendo `/convite/{code}` em 1 clique ou encerrar a sessão local de convidado.
- **Site institucional (`web/`)**:
  - **Open Graph / WhatsApp Preview**: meta tags `og:title`, `og:description`, `og:image`, `twitter:card` com arte Atlântico oficial (`web/assets/og-listua.png` / SVG) para links compartilhados no WhatsApp.
  - **Entrar com código na home (`web/index.html`)**: campo/botão rápido para quem recebeu apenas o código `LST-XXXXXX` digitado.

### Lote B — App PWA: Orçamento, Zoom de Foto e Busca Rápida ([LISTUA-0013](../../tarefas/LISTUA-0013.md))
- **Indicador visual de orçamento** em `ListDetailScreen` e `MarketScreen`: barra de progresso colorida conforme consumo do `budget` (azul/esmeralda normal, âmbar ≥ 85%, coral > 100%) exibindo `R$ gasto / R$ orçamento`.
- **Zoom de foto ao tocar na miniatura** em `ListDetailScreen` e `MarketScreen` (Dialog responsivo com `InteractiveViewer`).
- **Busca rápida dentro da lista** em `ListDetailScreen` para localizar itens rapidamente por nome ou observação em listas maiores.

### Lote C — App PWA: Fila Offline Resiliente & Experiência Nativa PWA ([LISTUA-0014](../../tarefas/LISTUA-0014.md))
- **Fila offline local de checks**: quando `toggleItem` falha por ausência de rede no supermercado, o check fica pendente em `LocalStorageService` (com indicador discreto na tela) e é sincronizado automaticamente assim que a conexão retorna.
- **PWA instalável Atlântico**: `app/web/manifest.json` completo com branding **Listua**, cores Atlântico (`#0D1B2A`), `display: "standalone"` e banner discreto **"Adicionar à tela inicial"** quando o navegador suportar `beforeinstallprompt`.

## Conformidade
Todos os itens respeitam os [17 pontos obrigatórios de LGPD, acessibilidade e proteção jurídica](../../produto/conformidade-e-lgpd.md), incluindo zero trackers externos e respeito a `prefers-reduced-motion`.
