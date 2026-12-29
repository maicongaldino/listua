# Checklist de Publicação — Listua (Supabase + Northflank + Cloudflare Pages)

Este guia reúne, em ordem, os passos finais para colocar o **Listua** no ar em produção/homologação.

---

## 1. Supabase (Banco PostgreSQL + Auth + Realtime + Storage)
1. Crie um projeto gratuito em `supabase.com`.
2. Abra **SQL Editor** e execute [supabase/migrations/20261229000001_initial_listua_schema.sql](../supabase/migrations/20261229000001_initial_listua_schema.sql).
3. Em **Authentication → Providers**:
   - Ative **Email** (OTP de 6 dígitos sem senha; no template de e-mail use `{{ .Token }}`).
   - Ative **Google** (informe Client ID e Secret do Google Cloud Console e adicione `https://app.listua.app` em *Redirect URLs*).
   - *(Opcional iOS)* Ative **Apple**.
4. Anote os 4 valores em **Project Settings → API / Database**:
   - `SUPABASE_URL` (ex.: `https://xxxxx.supabase.co`)
   - `SUPABASE_ANON_KEY`
   - `JWT Secret`
   - `Connection String` PostgreSQL

---

## 2. Northflank (Backend `Listua.API` .NET 10)
1. Crie um serviço **Combined Service** apontando para o repositório `maicongaldino/listua`.
2. Em **Build Options**, selecione **Dockerfile** com caminho `backend/Dockerfile` e contexto `backend`.
3. Configure porta HTTP `8080` e health check `/health`.
4. Adicione as variáveis de ambiente (modelo em [backend/.env.example](../backend/.env.example)):
   - `ConnectionStrings__DefaultConnection`
   - `Supabase__JwtSecret`
   - `Supabase__Issuer` (`https://xxxxx.supabase.co/auth/v1`)
   - `Supabase__Audience` (`authenticated`)
   - `Supabase__AllowDevHeaderFallback` (`false`)
   - `Cors__AllowedOrigins__0` (`https://app.listua.app`)
   - `Cors__AllowedOrigins__1` (`https://listua.app`)
5. Teste `GET https://SUA-API/health` — deve responder `database: "postgresql"` e `auth: "supabase-jwt"`.

---

## 3. Cloudflare Pages (Site `listua-web` + App PWA `listua-app`)
1. No painel do **Cloudflare Pages**, crie dois projetos: `listua-web` e `listua-app`.
2. No GitHub (`Settings → Environments`), crie os ambientes **`homologacao`** (branch `develop`) e **`producao`** (branch `master`) e cadastre:
   - **Variable:** `LISTUA_DEPLOY_HOMOLOGACAO` = `true` (em `homologacao`) e `LISTUA_DEPLOY_PRODUCAO` = `true` (em `producao`)
   - **Secrets:**
     - `NORTHFLANK_API_TOKEN`, `NORTHFLANK_PROJECT_ID`, `NORTHFLANK_SERVICE_ID` *(deploy automático do Backend .NET 10)*
     - `CLOUDFLARE_API_TOKEN` (permissão *Cloudflare Pages: Edit*)
     - `CLOUDFLARE_ACCOUNT_ID`
     - `LISTUA_API_URL` (URL do Northflank, ex.: `https://api.listua.app`)
     - `SUPABASE_URL`
     - `SUPABASE_ANON_KEY`
     - `SUPABASE_MIGRATOR_DB` *(opcional — aplica migrations idempotentes automaticamente antes do deploy)*
3. **Homologação** (`develop`) publica automaticamente a cada push. **Produção** (`master`) é **100% manual** via *Actions → CD - Publica Backend, Site e App em Produção (Manual) → Run workflow* (digitando `PUBLICAR`).

---

## 4. Testar no iPhone como App em Tela Cheia (PWA)
1. Abra `https://app.listua.app` (ou a URL `*.pages.dev` gerada pela Cloudflare) no **Safari** do iPhone.
2. Toque em **Compartilhar → Adicionar à Tela de Início**.
3. O ícone oficial **Listua Atlântico** aparecerá na Home do iPhone e abrirá em tela cheia com sincronização em tempo real!
