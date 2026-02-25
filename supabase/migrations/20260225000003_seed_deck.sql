-- Migration: Seed the default Rider-Waite-Smith deck.
-- A fixed UUID is used so Task 03 can reference it reliably when seeding the 78 cards.
-- The 78 cards themselves are seeded in Task 03.

insert into public.decks (id, name, description, is_default)
values (
  'a0000000-0000-0000-0000-000000000001',
  'Rider-Waite-Smith',
  'The classic tarot deck illustrated by Pamela Colman Smith under the direction of Arthur Edward Waite, first published in 1909.',
  true
);
