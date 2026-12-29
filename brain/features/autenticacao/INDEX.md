# Feature — Autenticação & Perfil Mínimo (LGPD)

## Objetivo
Permitir acesso rápido e sem atrito ao **Listua** via **Google**, **Apple (iOS)**, **E-mail com código OTP de 6 dígitos** (sem senha) e **Convidado por link**, coletando estritamente os dados necessários ([conformidade-e-lgpd.md](../../produto/conformidade-e-lgpd.md)).

## Requisitos
- Login principal em 1 toque com **Google** (via Supabase Auth).
- Login com **Apple** exibido no iOS (exigência da Apple App Store Guideline 4.8).
- Login alternativo sem senha por **E-mail + código OTP de 6 dígitos** (`signInWithOtp` / `verifyOtp`) com expiração curta e cooldown de 60s para reenvio.
- Entrada de **Convidado por link do WhatsApp** sem obrigar criação de conta (informando apenas apelido).
- Perfil mínimo: **Apelido (`display_name`)**, **Foto opcional (`avatar_url`)** com fallback para iniciais Atlântico, **Preferências** (tema, movimento reduzido, notificações) e registro de aceite de **Termos/Privacidade**.

## Regras
- Nunca pedir CPF, telefone, data de nascimento, gênero, endereço ou `@username` único.
- O e-mail do usuário é privado e nunca é exibido a outros participantes da lista.
- No 1º acesso via E-mail OTP, solicitar apenas o **apelido** (foto opcional e pulável).
- Em produção, configurar SMTP transacional (ex.: Resend/Brevo) no Supabase Auth para evitar limite de envios de e-mail.

## Fluxos
1. **Google / Apple**: toque único → pré-preenche apelido (1º nome) e foto → entra direto em *Listas*.
2. **E-mail OTP**: informar e-mail → receber código de 6 dígitos → validar código → (1º acesso) informar apelido → entra em *Listas*.
3. **Perfil**: editar apelido, trocar/remover foto de perfil, consultar Privacidade/Termos/LGPD e sair da conta.

## Dados
- Backend: entidade `UserProfile` (`GET/PUT /api/v1/users/me`) em Clean Architecture.
- App: `AuthRepository` abstrato em `app/lib/data/repositories/auth/` (local em dev; Supabase Auth na `LISTUA-0005`).

## Interface
- Tela de Login na paleta Atlântico (Dark padrão + Light cinza fosco), foco visível de teclado, alvos `>= 48dp` e links clicáveis para Termos e Política de Privacidade.

## Testes
- Unitários de `LoginViewModel` (Google, E-mail OTP, validação de código e apelido).
- Unitários e de integração de `UserProfile` e `/api/v1/users/me` no backend `.NET`.
- Widget test ponta a ponta cobrindo Login → Listas → Modo Mercado → Perfil.

## Evoluções
- Conectar `AuthRepositorySupabase` e validação de JWT real do Supabase na `LISTUA-0005`.
