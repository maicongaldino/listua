-- Listua — Schema inicial PostgreSQL + Supabase Realtime + RLS + Storage
-- Compatível 1:1 com o mapeamento EF Core (Listua.Infrastructure)

-- 1. Tabela de Perfis Mínimos (LGPD)
CREATE TABLE IF NOT EXISTS public.user_profiles (
    "Id" uuid PRIMARY KEY,
    "AuthUserId" varchar(128) NOT NULL UNIQUE,
    "DisplayName" varchar(40) NOT NULL,
    "Email" varchar(200),
    "AuthProvider" varchar(32) NOT NULL DEFAULT 'google',
    "AvatarUrl" varchar(500),
    "AcceptedTermsVersion" varchar(20) NOT NULL DEFAULT '1.0',
    "AcceptedTermsAtUtc" timestamptz NOT NULL DEFAULT now(),
    "ThemePreference" varchar(16) NOT NULL DEFAULT 'dark',
    "ReducedMotion" boolean NOT NULL DEFAULT false,
    "NotificationsEnabled" boolean NOT NULL DEFAULT true,
    "CreatedAtUtc" timestamptz NOT NULL DEFAULT now(),
    "UpdatedAtUtc" timestamptz NOT NULL DEFAULT now()
);

-- 2. Tabela de Listas de Compras Colaborativas
CREATE TABLE IF NOT EXISTS public.shopping_lists (
    "Id" uuid PRIMARY KEY,
    "Title" varchar(100) NOT NULL,
    "Category" varchar(40) NOT NULL DEFAULT 'Mercado',
    "BudgetAmount" numeric(12, 2),
    "OwnerName" varchar(80) NOT NULL DEFAULT 'Você',
    "ShareCodeValue" varchar(20) NOT NULL UNIQUE,
    "IsCompleted" boolean NOT NULL DEFAULT false,
    "CreatedAtUtc" timestamptz NOT NULL DEFAULT now(),
    "UpdatedAtUtc" timestamptz NOT NULL DEFAULT now()
);

-- 3. Tabela de Itens da Lista
CREATE TABLE IF NOT EXISTS public.shopping_items (
    "Id" uuid PRIMARY KEY,
    "ShoppingListId" uuid NOT NULL REFERENCES public.shopping_lists("Id") ON DELETE CASCADE,
    "Name" varchar(120) NOT NULL,
    "QuantityValue" numeric(10, 3) NOT NULL DEFAULT 1,
    "Unit" varchar(20) NOT NULL DEFAULT 'un',
    "Notes" varchar(300),
    "EstimatedPrice" numeric(12, 2),
    "PhotoUrl" varchar(500),
    "Barcode" varchar(64),
    "IsPurchased" boolean NOT NULL DEFAULT false,
    "PurchasedBy" varchar(80),
    "PurchasedAtUtc" timestamptz,
    "CreatedAtUtc" timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS ix_shopping_items_list_id
    ON public.shopping_items ("ShoppingListId");

-- 4. Row-Level Security (RLS)
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shopping_lists ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shopping_items ENABLE ROW LEVEL SECURITY;

-- Cada usuário autenticado lê e atualiza apenas o próprio perfil
DROP POLICY IF EXISTS "user_profiles_select_own" ON public.user_profiles;
CREATE POLICY "user_profiles_select_own"
    ON public.user_profiles FOR SELECT
    USING (auth.uid()::text = "AuthUserId");

DROP POLICY IF EXISTS "user_profiles_upsert_own" ON public.user_profiles;
CREATE POLICY "user_profiles_upsert_own"
    ON public.user_profiles FOR ALL
    USING (auth.uid()::text = "AuthUserId")
    WITH CHECK (auth.uid()::text = "AuthUserId");

-- Listas e itens: leitura/colaboração controlada pelo backend (service_role) eRealtime por canal da lista
DROP POLICY IF EXISTS "shopping_lists_authenticated_read" ON public.shopping_lists;
CREATE POLICY "shopping_lists_authenticated_read"
    ON public.shopping_lists FOR SELECT
    TO authenticated
    USING (true);

DROP POLICY IF EXISTS "shopping_items_authenticated_read" ON public.shopping_items;
CREATE POLICY "shopping_items_authenticated_read"
    ON public.shopping_items FOR SELECT
    TO authenticated
    USING (true);

-- 5. Habilitar Supabase Realtime para sincronização colaborativa (sem RabbitMQ)
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime' AND tablename = 'shopping_lists'
    ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.shopping_lists;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime' AND tablename = 'shopping_items'
    ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.shopping_items;
    END IF;
END $$;

-- 6. Bucket de Storage para fotos opcionais de produtos (máx. 5 MB, imagens)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'item-photos',
    'item-photos',
    true,
    5242880,
    ARRAY['image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO NOTHING;
