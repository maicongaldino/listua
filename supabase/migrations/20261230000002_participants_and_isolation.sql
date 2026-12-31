-- Listua — Migration 2: Isolamento multiusuário (OwnerAuthUserId), Participantes reais e Autoria de itens
-- Idempotente — compatível 1:1 com EF Core (Listua.Infrastructure)

-- 1. Dono autenticado em shopping_lists
ALTER TABLE public.shopping_lists
    ADD COLUMN IF NOT EXISTS "OwnerAuthUserId" varchar(128);

CREATE INDEX IF NOT EXISTS ix_shopping_lists_owner_auth_user_id
    ON public.shopping_lists ("OwnerAuthUserId");

-- 2. Autoria do item adicionado (para notificação curta in-list aos participantes)
ALTER TABLE public.shopping_items
    ADD COLUMN IF NOT EXISTS "AddedBy" varchar(80);

ALTER TABLE public.shopping_items
    ADD COLUMN IF NOT EXISTS "AddedByAuthUserId" varchar(128);

-- 3. Tabela de Participantes da Lista (Dono + Convidados/Colaboradores)
CREATE TABLE IF NOT EXISTS public.shopping_list_participants (
    "Id" uuid PRIMARY KEY,
    "ShoppingListId" uuid NOT NULL REFERENCES public.shopping_lists("Id") ON DELETE CASCADE,
    "AuthUserId" varchar(128),
    "DisplayName" varchar(80) NOT NULL,
    "Role" varchar(20) NOT NULL DEFAULT 'participant',
    "JoinedAtUtc" timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS ix_shopping_list_participants_list_user
    ON public.shopping_list_participants ("ShoppingListId", "AuthUserId");

-- 4. RLS em shopping_list_participants
ALTER TABLE public.shopping_list_participants ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "shopping_list_participants_authenticated_read" ON public.shopping_list_participants;
CREATE POLICY "shopping_list_participants_authenticated_read"
    ON public.shopping_list_participants FOR SELECT
    TO authenticated
    USING (true);

-- 5. Habilitar Realtime em shopping_list_participants
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_publication_tables
        WHERE pubname = 'supabase_realtime' AND tablename = 'shopping_list_participants'
    ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.shopping_list_participants;
    END IF;
END $$;
