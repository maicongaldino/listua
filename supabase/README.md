# Supabase — Configuração do Projeto Listua

Este diretório concentra o schema SQL, políticas RLS, publicação Realtime e bucket de Storage usados pelo **Listua**.

## Passo a passo para ligar em produção/homologação

1. **Banco de Dados & Realtime**:
   - No painel do Supabase, abra **SQL Editor** e execute [20261229000001_initial_listua_schema.sql](migrations/20261229000001_initial_listua_schema.sql).
2. **Autenticação (Supabase Auth)**:
   - Ative **Google OAuth** (Android, iOS e Web).
   - Ative **Apple Sign-In** (obrigatório para App Store iOS).
   - Ative **Email OTP** (código de 6 dígitos sem senha) em *Authentication → Providers → Email* (desabilite *Confirm email link* e use template com `{{ .Token }}`).
3. **Backend (`Listua.API` no Northflank)**:
   - Configure as variáveis listadas em [backend/.env.example](../backend/.env.example):
     - `ConnectionStrings__DefaultConnection`
     - `Supabase__JwtSecret`
     - `Supabase__Issuer`
     - `Supabase__AllowDevHeaderFallback=false`
4. **App Flutter**:
   - Rode ou compile passando `--dart-define`:
     ```bash
     flutter run \
       --dart-define=LISTUA_API_URL=https://api.listua.app \
       --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co \
       --dart-define=SUPABASE_ANON_KEY=SUA-ANON-KEY
     ```
   - Sem `--dart-define=LISTUA_API_URL`, o app inicia automaticamente em modo local/offline para desenvolvimento e testes rápidos.
