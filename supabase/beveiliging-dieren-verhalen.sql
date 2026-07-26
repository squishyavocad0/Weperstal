-- ═══════════════════════════════════════════════════════════════════════
--  De Weperstal — dieren, verhalen en foto-uploads afschermen
--  Voer dit bestand één keer uit in de SQL Editor van je Supabase-project
--  (na schema.sql, storage.sql en rollen.sql).
--
--  De regels voor dieren, verhalen en de fotomap stonden nog open voor
--  "elke ingelogde gebruiker", zonder te checken of iemand echt bij
--  admin_roles hoort. Dit bestand repareert dat: voortaan moet je
--  ergens in admin_roles staan (beheerder óf stalhulp) om iets te
--  mogen aanpassen. Publiek lezen van gepubliceerde content en publiek
--  bekijken van foto's blijft ongewijzigd.
-- ═══════════════════════════════════════════════════════════════════════

-- Helper: staat de ingelogde gebruiker in admin_roles (ongeacht rol)?
create or replace function public.is_teamlid()
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.admin_roles where user_id = auth.uid()
  );
$$;

grant execute on function public.is_teamlid() to authenticated;

-- ── Dieren ────────────────────────────────────────────────────────────
drop policy if exists "beheer dieren" on public.animals;
create policy "beheer dieren" on public.animals
  for all to authenticated
  using (public.is_teamlid()) with check (public.is_teamlid());

-- ── Verhalen ──────────────────────────────────────────────────────────
drop policy if exists "beheer verhalen" on public.stories;
create policy "beheer verhalen" on public.stories
  for all to authenticated
  using (public.is_teamlid()) with check (public.is_teamlid());

-- ── Foto-opslag (media-bucket) ───────────────────────────────────────
drop policy if exists "beheerder uploadt media" on storage.objects;
create policy "beheerder uploadt media"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'media' and public.is_teamlid());

drop policy if exists "beheerder wijzigt media" on storage.objects;
create policy "beheerder wijzigt media"
  on storage.objects for update to authenticated
  using (bucket_id = 'media' and public.is_teamlid());

drop policy if exists "beheerder verwijdert media" on storage.objects;
create policy "beheerder verwijdert media"
  on storage.objects for delete to authenticated
  using (bucket_id = 'media' and public.is_teamlid());
