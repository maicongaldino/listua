# Listua Web (Cloudflare Pages)

Site público leve do **Listua** (*"Sua lista, feita junto."*) construído com HTML/CSS/JS puro, identidade visual **Atlântico** (Dark padrão + Light cinza suave sem `#FFFFFF`), zero trackers e conformidade LGPD/WCAG.

## Rotas incluídas
- `/` — Landing page oficial com prévia interativa do Modo Mercado.
- `/convite/:codigo` — Entrada instantânea para convidados vindos do WhatsApp sem criação de conta obrigatória (com deep link `listua://convite/:codigo`).
- `/privacidade/` — Política de Privacidade (LGPD).
- `/termos/` — Termos de Serviço.
- `/cookies/` — Política de Cookies e Reembolso.

## Deploy no Cloudflare Pages
1. Conecte o repositório `maicongaldino/listua` no painel **Cloudflare Pages**.
2. Configure:
   - **Production branch:** `master`
   - **Build command:** *(deixar vazio — estático puro)*
   - **Build output directory:** `web`
3. As regras de `_redirects` e `_headers` são aplicadas automaticamente pela Cloudflare.
