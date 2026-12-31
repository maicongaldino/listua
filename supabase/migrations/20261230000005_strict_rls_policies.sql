-- Listua — Migration 5: Políticas RLS estritas por dono/participante (fecha leitura aberta USING (true))
-- Idempotente — usa função SECURITY DEFINER sem recursão para performance no REST e Realtime

CREATE OR REPLACE FUNCTION public.listua_user_can_access_list(target_list_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.shopping_lists l
        WHERE l."Id" = target_list_id
          AND (
              l."OwnerAuthUserId" = (SELECT auth.uid())::text
              OR EXISTS (
                  SELECT 1
                  FROM public.shopping_list_participants p
                  WHERE p."ShoppingListId" = l."Id"
                    AND p."AuthUserId" = (SELECT auth.uid())::text
              )
          )
    );
$$;

REVOKE ALL ON FUNCTION public.listua_user_can_access_list(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.listua_user_can_access_list(uuid) TO authenticated;

-- 1. shopping_lists: usuário autenticado lê apenas listas onde é dono ou participante
DROP POLICY IF EXISTS "shopping_lists_authenticated_read" ON public.shopping_lists;
CREATE POLICY "shopping_lists_authenticated_read"
    ON public.shopping_lists FOR SELECT
    TO authenticated
    USING (public.listua_user_can_access_list("Id"));

-- 2. shopping_items: usuário autenticado lê apenas itens das listas que tem acesso
DROP POLICY IF EXISTS "shopping_items_authenticated_read" ON public.shopping_items;
CREATE POLICY "shopping_items_authenticated_read"
    ON public.shopping_items FOR SELECT
    TO authenticated
    USING (public.listua_user_can_access_list("ShoppingListId"));

-- 3. shopping_list_participants: usuário autenticado lê apenas participantes das listas que tem acesso
DROP POLICY IF EXISTS "shopping_list_participants_authenticated_read" ON public.shopping_list_participants;
CREATE POLICY "shopping_list_participants_authenticated_read"
    ON public.shopping_list_participants FOR SELECT
    TO authenticated
    USING (public.listua_user_can_access_list("ShoppingListId"));
