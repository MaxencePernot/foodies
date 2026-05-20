-- ================================================================
-- MISE À JOUR — Statut personnel par utilisateur
-- Collez ce bloc dans SQL Editor → Run
-- ================================================================

-- Table de statut personnel (un statut par user par restaurant)
create table if not exists user_restaurant_status (
  id            bigint generated always as identity primary key,
  user_id       uuid references profiles(id) on delete cascade not null,
  restaurant_id bigint references restaurants(id) on delete cascade not null,
  statut        text default 'tester' check (statut in ('teste', 'tester')),
  created_at    timestamp with time zone default now(),
  unique(user_id, restaurant_id)
);

alter table user_restaurant_status enable row level security;

create policy "statut lisible par tous"
  on user_restaurant_status for select using (true);

create policy "statut modifiable par owner"
  on user_restaurant_status for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);


-- ================================================================
-- CORRECTION UPLOAD PHOTOS + SUPPRESSION RESTAURANTS
-- Collez ce bloc dans SQL Editor → Run
-- ================================================================

-- Correction des politiques Storage pour les photos
drop policy if exists "photos publiques en lecture" on storage.objects;
drop policy if exists "upload autorisé si connecté" on storage.objects;
drop policy if exists "suppression par owner" on storage.objects;

insert into storage.buckets (id, name, public)
values ('restaurant-photos', 'restaurant-photos', true)
on conflict (id) do update set public = true;

create policy "storage_select"
  on storage.objects for select
  using ( bucket_id = 'restaurant-photos' );

create policy "storage_insert"
  on storage.objects for insert
  with check ( bucket_id = 'restaurant-photos' AND auth.role() = 'authenticated' );

create policy "storage_delete"
  on storage.objects for delete
  using ( bucket_id = 'restaurant-photos' AND auth.role() = 'authenticated' );
