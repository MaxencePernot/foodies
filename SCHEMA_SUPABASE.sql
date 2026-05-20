-- ================================================================
-- FOODIES — Schéma Supabase complet
-- Copiez-collez ce code dans SQL Editor de Supabase puis cliquez Run
-- ================================================================

-- 1. Table des profils utilisateurs
create table if not exists profiles (
  id          uuid references auth.users on delete cascade primary key,
  username    text not null,
  email       text,
  created_at  timestamp with time zone default now()
);

-- 2. Table des restaurants
create table if not exists restaurants (
  id            bigint generated always as identity primary key,
  nom           text not null,
  adresse       text not null,
  type_cuisine  text default 'Autre',
  statut        text default 'teste' check (statut in ('teste', 'tester')),
  niveau_prix   integer default 2 check (niveau_prix between 1 and 4),
  note_moyenne  numeric(3,1),
  nb_avis       integer default 0,
  lat           numeric(10,7),
  lng           numeric(10,7),
  date_visite   date,
  added_by      uuid references profiles(id),
  created_at    timestamp with time zone default now()
);

-- 3. Table des avis
create table if not exists reviews (
  id             bigint generated always as identity primary key,
  restaurant_id  bigint references restaurants(id) on delete cascade not null,
  user_id        uuid references profiles(id) on delete cascade not null,
  note           integer not null check (note between 1 and 5),
  commentaire    text,
  created_at     timestamp with time zone default now(),
  unique(restaurant_id, user_id)
);

-- 4. Table des photos
create table if not exists photos (
  id             bigint generated always as identity primary key,
  restaurant_id  bigint references restaurants(id) on delete cascade not null,
  url            text not null,
  created_at     timestamp with time zone default now()
);

-- ================================================================
-- SÉCURITÉ (Row Level Security)
-- ================================================================

alter table profiles    enable row level security;
alter table restaurants enable row level security;
alter table reviews     enable row level security;
alter table photos      enable row level security;

-- Profiles : lecture publique, modification par le propriétaire
create policy "profils lisibles par tous"   on profiles for select using (true);
create policy "profil modifiable par owner" on profiles for update using (auth.uid() = id);
create policy "profil insertion libre"      on profiles for insert with check (true);

-- Restaurants : lecture publique, écriture pour les connectés
create policy "restaurants lisibles par tous"   on restaurants for select using (true);
create policy "restaurants ajoutables si connecté" on restaurants for insert with check (auth.uid() is not null);
create policy "restaurants modifiables si connecté" on restaurants for update using (auth.uid() is not null);
create policy "restaurants supprimables par owner"  on restaurants for delete using (auth.uid() = added_by);

-- Reviews : lecture publique, CRUD par le propriétaire
create policy "avis lisibles par tous"       on reviews for select using (true);
create policy "avis ajoutables si connecté"  on reviews for insert with check (auth.uid() = user_id);
create policy "avis modifiables par owner"   on reviews for update using (auth.uid() = user_id);
create policy "avis supprimables par owner"  on reviews for delete using (auth.uid() = user_id);

-- Photos : lecture publique, ajout pour les connectés
create policy "photos lisibles par tous"     on photos for select using (true);
create policy "photos ajoutables si connecté" on photos for insert with check (auth.uid() is not null);

-- ================================================================
-- STORAGE pour les photos
-- ================================================================

-- Créez manuellement le bucket "restaurant-photos" dans
-- Storage > New Bucket > nom: restaurant-photos > Public: OUI

-- ================================================================
-- TRIGGER : créer le profil automatiquement à l'inscription
-- ================================================================

create or replace function handle_new_user()
returns trigger language plpgsql security definer as $$
begin
  insert into public.profiles (id, username, email)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'username', split_part(new.email, '@', 1)),
    new.email
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure handle_new_user();


-- ================================================================
-- POLITIQUE STORAGE pour le bucket restaurant-photos
-- Copiez-collez ce bloc séparément dans SQL Editor si l'upload
-- de photos ne fonctionne pas
-- ================================================================

insert into storage.buckets (id, name, public)
values ('restaurant-photos', 'restaurant-photos', true)
on conflict (id) do update set public = true;

create policy "photos publiques en lecture"
  on storage.objects for select
  using ( bucket_id = 'restaurant-photos' );

create policy "upload autorisé si connecté"
  on storage.objects for insert
  with check ( bucket_id = 'restaurant-photos' AND auth.uid() is not null );

create policy "suppression par owner"
  on storage.objects for delete
  using ( bucket_id = 'restaurant-photos' AND auth.uid() is not null );
