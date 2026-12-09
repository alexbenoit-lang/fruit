-- Fruits Partagés — schéma MVP (à exécuter dans l'éditeur SQL Supabase)

-- ============================================================
-- Profils
-- ============================================================
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null,
  is_organization boolean not null default false,
  organization_name text,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "profils lisibles par tous"
  on public.profiles for select using (true);

create policy "chacun crée son profil"
  on public.profiles for insert with check (auth.uid() = id);

create policy "chacun modifie son profil"
  on public.profiles for update using (auth.uid() = id);

-- Création automatique du profil à l'inscription
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, display_name, is_organization, organization_name)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'display_name', 'Utilisateur'),
    coalesce((new.raw_user_meta_data ->> 'is_organization')::boolean, false),
    new.raw_user_meta_data ->> 'organization_name'
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ============================================================
-- Arbres
-- status : 'private' (particulier), 'public' (mairie/entreprise), 'wild' (spontané)
-- ============================================================
create table if not exists public.trees (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null references public.profiles (id) on delete cascade,
  organization_id uuid references public.profiles (id) on delete set null,
  status text not null default 'private'
    check (status in ('private', 'public', 'wild')),
  fruit_type text not null,
  description text,
  harvest_period text,
  latitude double precision not null,
  longitude double precision not null,
  created_at timestamptz not null default now()
);

create index if not exists trees_status_idx on public.trees (status);
create index if not exists trees_geo_idx on public.trees (latitude, longitude);

alter table public.trees enable row level security;

create policy "arbres lisibles par tous"
  on public.trees for select using (true);

create policy "un utilisateur connecté ajoute un arbre"
  on public.trees for insert with check (auth.uid() = created_by);

create policy "le propriétaire modifie son arbre"
  on public.trees for update using (auth.uid() = created_by);

create policy "le propriétaire supprime son arbre"
  on public.trees for delete using (auth.uid() = created_by);

-- ============================================================
-- Événements de récolte (créneaux ouverts par un propriétaire
-- ou une organisation)
-- ============================================================
create table if not exists public.harvest_events (
  id uuid primary key default gen_random_uuid(),
  tree_id uuid not null references public.trees (id) on delete cascade,
  organizer uuid not null references public.profiles (id) on delete cascade,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  max_participants int not null default 10,
  notes text,
  created_at timestamptz not null default now(),
  check (ends_at > starts_at)
);

alter table public.harvest_events enable row level security;

create policy "récoltes lisibles par tous"
  on public.harvest_events for select using (true);

create policy "le propriétaire de l'arbre organise des récoltes"
  on public.harvest_events for insert
  with check (auth.uid() = organizer and exists (
    select 1 from public.trees t
    where t.id = tree_id and t.created_by = auth.uid()
  ));

create policy "l'organisateur modifie sa récolte"
  on public.harvest_events for update using (auth.uid() = organizer);

create policy "l'organisateur supprime sa récolte"
  on public.harvest_events for delete using (auth.uid() = organizer);

-- ============================================================
-- Participations aux récoltes
-- ============================================================
create table if not exists public.harvest_participations (
  event_id uuid not null references public.harvest_events (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (event_id, user_id)
);

alter table public.harvest_participations enable row level security;

create policy "participations lisibles par tous"
  on public.harvest_participations for select using (true);

create policy "un utilisateur connecté s'inscrit"
  on public.harvest_participations for insert with check (auth.uid() = user_id);

create policy "chacun annule sa participation"
  on public.harvest_participations for delete using (auth.uid() = user_id);

-- ============================================================
-- Signalements de l'état des fruits
-- report_type : 'ripe' (mûrs), 'picked' (cueillis), 'damaged' (abîmés)
-- ============================================================
create table if not exists public.tree_reports (
  id uuid primary key default gen_random_uuid(),
  tree_id uuid not null references public.trees (id) on delete cascade,
  reported_by uuid not null references public.profiles (id) on delete cascade,
  report_type text not null check (report_type in ('ripe', 'picked', 'damaged')),
  note text,
  created_at timestamptz not null default now()
);

create index if not exists tree_reports_tree_idx on public.tree_reports (tree_id, created_at desc);

alter table public.tree_reports enable row level security;

create policy "signalements lisibles par tous"
  on public.tree_reports for select using (true);

create policy "un utilisateur connecté signale"
  on public.tree_reports for insert with check (auth.uid() = reported_by);
