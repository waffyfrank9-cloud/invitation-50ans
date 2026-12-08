-- =====================================================================
-- Invitation 50 ans : schéma de base de données (Supabase / PostgreSQL)
--
-- À coller UNE FOIS dans Supabase > SQL Editor, puis "Run".
--
-- AVANT DE LANCER : dans l'éditeur SQL de Supabase (pas dans ce fichier),
-- remplacez  votre-email@exemple.com  par l'e-mail du compte administrateur
-- (voir la fonction is_admin plus bas). Ainsi votre e-mail ne reste pas
-- écrit dans le dépôt GitHub public.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Tables
-- ---------------------------------------------------------------------

create table if not exists public.reservations (
  id          uuid primary key default gen_random_uuid(),
  created_at  timestamptz not null default now(),
  code        text not null unique check (code ~ '^ANS50-[A-Z0-9]{5}$'),
  nom         text not null check (char_length(btrim(nom)) between 3 and 120),
  telephone   text not null check (telephone ~ '^\+237[26][0-9]{8}$'),
  email       text check (email is null
                          or (char_length(email) <= 160
                              and email ~ '^[^\s@]+@[^\s@]+\.[^\s@]{2,}$')),
  presence    text not null check (presence in ('oui', 'non')),
  personnes   smallint not null check (personnes between 0 and 10),
  message     text check (message is null or char_length(message) <= 1000),
  check (
    (presence = 'oui' and personnes between 1 and 10)
    or (presence = 'non' and personnes = 0)
  )
);

-- Une ligne par ouverture du site (une seule par session de navigation).
-- Aucune adresse IP n'est enregistrée : seulement un identifiant aléatoire
-- stocké dans le navigateur, pour distinguer les visiteurs uniques.
create table if not exists public.visits (
  id          bigint generated always as identity primary key,
  created_at  timestamptz not null default now(),
  visitor_id  text not null check (visitor_id ~ '^[a-zA-Z0-9-]{8,64}$'),
  source      text check (source is null or source ~ '^[a-z0-9_-]{1,30}$')
);

create index if not exists visits_created_at_idx on public.visits (created_at);

-- ---------------------------------------------------------------------
-- 2. Qui est administrateur ?
--    Remplacez l'e-mail ci-dessous dans l'éditeur SQL avant de lancer.
-- ---------------------------------------------------------------------

create or replace function public.is_admin()
returns boolean
language sql
stable
as $$
  select coalesce(auth.jwt() ->> 'email', '') = 'votre-email@exemple.com'
$$;

-- ---------------------------------------------------------------------
-- 3. Sécurité : le public peut seulement AJOUTER, jamais lire.
--    Seul l'administrateur peut lire, modifier et supprimer.
-- ---------------------------------------------------------------------

alter table public.reservations enable row level security;
alter table public.visits       enable row level security;

revoke all on public.reservations from anon, authenticated;
revoke all on public.visits       from anon, authenticated;

grant insert                 on public.reservations to anon, authenticated;
grant select, update, delete on public.reservations to authenticated;
grant insert                 on public.visits       to anon, authenticated;
grant select, delete         on public.visits       to authenticated;

drop policy if exists reservations_insert       on public.reservations;
drop policy if exists reservations_admin_select on public.reservations;
drop policy if exists reservations_admin_update on public.reservations;
drop policy if exists reservations_admin_delete on public.reservations;
drop policy if exists visits_insert             on public.visits;
drop policy if exists visits_admin_select       on public.visits;
drop policy if exists visits_admin_delete       on public.visits;

create policy reservations_insert
  on public.reservations for insert
  to anon, authenticated
  with check (true);

create policy reservations_admin_select
  on public.reservations for select
  to authenticated
  using (public.is_admin());

create policy reservations_admin_update
  on public.reservations for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

create policy reservations_admin_delete
  on public.reservations for delete
  to authenticated
  using (public.is_admin());

create policy visits_insert
  on public.visits for insert
  to anon, authenticated
  with check (true);

create policy visits_admin_select
  on public.visits for select
  to authenticated
  using (public.is_admin());

create policy visits_admin_delete
  on public.visits for delete
  to authenticated
  using (public.is_admin());

-- ---------------------------------------------------------------------
-- 4. Statistiques pour la page admin (refusées à tout autre compte)
-- ---------------------------------------------------------------------

create or replace function public.admin_stats()
returns json
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_admin() then
    raise exception 'acces refuse';
  end if;

  return json_build_object(
    'visites',           (select count(*) from public.visits),
    'visiteurs_uniques', (select count(distinct visitor_id) from public.visits),
    'reservations',      (select count(*) from public.reservations),
    'presents',          (select count(*) from public.reservations where presence = 'oui'),
    'absents',           (select count(*) from public.reservations where presence = 'non'),
    'personnes',         (select coalesce(sum(personnes), 0) from public.reservations where presence = 'oui'),
    'sources',           (select coalesce(json_object_agg(s, c), '{}'::json)
                          from (select coalesce(source, 'direct') as s, count(*) as c
                                from public.visits group by 1) t)
  );
end;
$$;

revoke all on function public.admin_stats() from public, anon;
grant execute on function public.admin_stats() to authenticated;
