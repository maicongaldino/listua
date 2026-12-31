-- Listua — Migration 4: Políticas RLS do bucket item-photos (Supabase Storage)
-- Idempotente — permite upload/exclusão apenas na pasta do próprio usuário autenticado

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'item-photos',
    'item-photos',
    true,
    5242880,
    ARRAY['image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "item_photos_public_read" ON storage.objects;
CREATE POLICY "item_photos_public_read"
    ON storage.objects FOR SELECT
    TO public
    USING (bucket_id = 'item-photos');

DROP POLICY IF EXISTS "item_photos_authenticated_upload_own" ON storage.objects;
CREATE POLICY "item_photos_authenticated_upload_own"
    ON storage.objects FOR INSERT
    TO authenticated
    WITH CHECK (
        bucket_id = 'item-photos'
        AND (storage.foldername(name))[1] = (select auth.uid())::text
    );

DROP POLICY IF EXISTS "item_photos_authenticated_delete_own" ON storage.objects;
CREATE POLICY "item_photos_authenticated_delete_own"
    ON storage.objects FOR DELETE
    TO authenticated
    USING (
        bucket_id = 'item-photos'
        AND (storage.foldername(name))[1] = (select auth.uid())::text
    );
