-- Migration: Row Level Security policies
-- Users can only read/write their own data.
-- decks and cards are public read (no client writes needed).

-- decks: public read, no client writes
alter table public.decks enable row level security;

create policy "Anyone can read decks"
  on public.decks for select
  using (true);

-- cards: public read, no client writes
alter table public.cards enable row level security;

create policy "Anyone can read cards"
  on public.cards for select
  using (true);

-- spread_templates: authenticated users own their rows via user_id
alter table public.spread_templates enable row level security;

create policy "Users can read their own spread templates"
  on public.spread_templates for select
  using (auth.uid() = user_id);

create policy "Users can insert their own spread templates"
  on public.spread_templates for insert
  with check (auth.uid() = user_id);

create policy "Users can update their own spread templates"
  on public.spread_templates for update
  using (auth.uid() = user_id);

create policy "Users can delete their own spread templates"
  on public.spread_templates for delete
  using (auth.uid() = user_id);

-- readings: authenticated users own their rows via user_id
alter table public.readings enable row level security;

create policy "Users can read their own readings"
  on public.readings for select
  using (auth.uid() = user_id);

create policy "Users can insert their own readings"
  on public.readings for insert
  with check (auth.uid() = user_id);

create policy "Users can update their own readings"
  on public.readings for update
  using (auth.uid() = user_id);

create policy "Users can delete their own readings"
  on public.readings for delete
  using (auth.uid() = user_id);

-- reading_cards: no user_id column — access is gated via parent reading ownership
alter table public.reading_cards enable row level security;

create policy "Users can read their own reading cards"
  on public.reading_cards for select
  using (
    reading_id in (select id from public.readings where user_id = auth.uid())
  );

create policy "Users can insert their own reading cards"
  on public.reading_cards for insert
  with check (
    reading_id in (select id from public.readings where user_id = auth.uid())
  );

create policy "Users can update their own reading cards"
  on public.reading_cards for update
  using (
    reading_id in (select id from public.readings where user_id = auth.uid())
  );

create policy "Users can delete their own reading cards"
  on public.reading_cards for delete
  using (
    reading_id in (select id from public.readings where user_id = auth.uid())
  );

-- reflections: no user_id column — access is gated via parent reading ownership
alter table public.reflections enable row level security;

create policy "Users can read their own reflections"
  on public.reflections for select
  using (
    reading_id in (select id from public.readings where user_id = auth.uid())
  );

create policy "Users can insert their own reflections"
  on public.reflections for insert
  with check (
    reading_id in (select id from public.readings where user_id = auth.uid())
  );

create policy "Users can update their own reflections"
  on public.reflections for update
  using (
    reading_id in (select id from public.readings where user_id = auth.uid())
  );

create policy "Users can delete their own reflections"
  on public.reflections for delete
  using (
    reading_id in (select id from public.readings where user_id = auth.uid())
  );
