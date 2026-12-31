-- Listua — Migration 3: Histórico de Compras persistido (shopping_history)
-- Idempotente — compatível 1:1 com EF Core (Listua.Infrastructure)

CREATE TABLE IF NOT EXISTS public.shopping_history (
    "Id" uuid PRIMARY KEY,
    "SourceListId" uuid,
    "OwnerAuthUserId" varchar(128),
    "Title" varchar(100) NOT NULL,
    "Category" varchar(40) NOT NULL DEFAULT 'Mercado',
    "TotalSpent" numeric(12,2) NOT NULL DEFAULT 0,
    "ItemsCount" integer NOT NULL DEFAULT 0,
    "ItemsJson" text NOT NULL DEFAULT '[]',
    "CompletedAtUtc" timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS ix_shopping_history_owner_completed
    ON public.shopping_history ("OwnerAuthUserId", "CompletedAtUtc" DESC);

ALTER TABLE public.shopping_history ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "shopping_history_owner_read" ON public.shopping_history;
CREATE POLICY "shopping_history_owner_read"
    ON public.shopping_history FOR SELECT
    TO authenticated
    USING ((select auth.uid())::text = "OwnerAuthUserId");
