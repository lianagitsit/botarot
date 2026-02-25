-- Migration: Create all application tables
-- Tables are created in dependency order (referenced tables first).

-- Decks (seeded, not user-created in v1)
create table public.decks (
  id          uuid    primary key default gen_random_uuid(),
  name        text    not null,
  description text,
  is_default  boolean not null default false
);

-- All 78 cards per deck (seeded at install, not user-created)
create table public.cards (
  id               uuid    primary key default gen_random_uuid(),
  deck_id          uuid    not null references public.decks(id),
  name             text    not null,
  suit             text    not null check (suit in ('major', 'cups', 'wands', 'swords', 'pentacles')),
  arcana           text    not null check (arcana in ('major', 'minor')),
  number           integer not null,
  meaning_upright  text    not null,
  meaning_reversed text    not null
);

create index cards_deck_id_idx on public.cards(deck_id);

-- User-saved spread layouts
create table public.spread_templates (
  id               uuid    primary key default gen_random_uuid(),
  user_id          uuid    not null references auth.users(id) on delete cascade,
  name             text    not null,
  description      text,
  source_image_url text,
  positions        jsonb   not null default '[]'::jsonb
);

create index spread_templates_user_id_idx on public.spread_templates(user_id);

-- A single tarot reading session
create table public.readings (
  id                 uuid        primary key default gen_random_uuid(),
  user_id            uuid        not null references auth.users(id) on delete cascade,
  created_at         timestamptz not null default now(),
  spread_template_id uuid        references public.spread_templates(id) on delete set null,
  photo_url          text,
  notes              text
);

create index readings_user_id_idx   on public.readings(user_id);
create index readings_created_at_idx on public.readings(created_at desc);

-- Individual cards within a reading
create table public.reading_cards (
  id             uuid    primary key default gen_random_uuid(),
  reading_id     uuid    not null references public.readings(id) on delete cascade,
  card_id        uuid    not null references public.cards(id),
  position_label text,
  orientation    text    not null check (orientation in ('upright', 'reversed')),
  ai_suggested   boolean not null default false
);

create index reading_cards_reading_id_idx on public.reading_cards(reading_id);
create index reading_cards_card_id_idx    on public.reading_cards(card_id);

-- Reflection entries (user notes + AI insights)
create table public.reflections (
  id           uuid        primary key default gen_random_uuid(),
  reading_id   uuid        not null references public.readings(id) on delete cascade,
  text         text        not null,
  ai_generated boolean     not null default false,
  created_at   timestamptz not null default now()
);

create index reflections_reading_id_idx on public.reflections(reading_id);
create index reflections_created_at_idx on public.reflections(created_at);
