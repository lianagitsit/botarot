# Tarot Tracker — Architecture Document

## Stack

| Layer            | Choice               | Notes                                                |
| ---------------- | -------------------- | ---------------------------------------------------- |
| Framework        | Expo (SDK 55+)       | New Architecture enabled by default                  |
| Language         | TypeScript           | Strict mode on                                       |
| Navigation       | Expo Router          | File-based routing                                   |
| Backend          | Supabase             | Postgres + Auth (magic link / email)                 |
| Local DB + Sync  | PowerSync            | SQLite on-device, syncs to Supabase Postgres         |
| 3D Visualization | Three.js via expo-gl | Galaxy screen only                                   |
| AI               | Anthropic Claude API | Vision (card recognition) + Messages (card insights) |
| Image Storage    | Supabase Storage     | Reading photos                                       |

---

## Folder Structure

Enforce this structure strictly. Do not create files outside it without a good reason documented in a comment.

```
/src
  /app                  # Expo Router screens (file-based routes)
    /(tabs)             # Bottom tab navigator
      index.tsx         # Journal (reading list)
      galaxy.tsx        # Galaxy visualization
    /reading
      [id].tsx          # Reading detail
      new.tsx           # New reading flow entry point
    /card
      [id].tsx          # Card detail (from galaxy tap)
  /components           # Pure UI components, no business logic
    /ui                 # Generic reusable elements (Button, Card, Badge, etc.)
    /reading            # Reading-specific components
    /galaxy             # Galaxy-specific components
  /db                   # PowerSync schema, models, queries
    schema.ts           # PowerSync table definitions
    models/             # One file per model (Reading, Card, SpreadTemplate, etc.)
    queries/            # Named query functions
  /services             # External API calls only
    claude.ts           # Claude vision + messages API
    supabase.ts         # Supabase client + auth helpers
  /hooks                # Shared React hooks
  /utils                # Pure functions (no side effects, no imports from /services or /db)
  /types                # Shared TypeScript types and interfaces
  /constants            # Static data: the 78 RWS cards, suit colors, etc.
```

---

## Data Model

### Supabase (Postgres) — source of truth

```sql
-- Decks (seeded, not user-created in v1)
decks (
  id uuid primary key,
  name text,
  description text,
  is_default boolean
)

-- All 78 cards, seeded at install
cards (
  id uuid primary key,
  deck_id uuid references decks,
  name text,
  suit text,           -- 'major', 'cups', 'wands', 'swords', 'pentacles'
  arcana text,         -- 'major' | 'minor'
  number integer,      -- 0-21 for major, 1-14 for minor
  meaning_upright text,
  meaning_reversed text
)

-- User-saved spread layouts
spread_templates (
  id uuid primary key,
  user_id uuid references auth.users,
  name text,
  description text,
  source_image_url text,
  positions jsonb       -- [{ id, label, x, y }] relative coordinates
)

-- A single tarot reading session
readings (
  id uuid primary key,
  user_id uuid references auth.users,
  created_at timestamptz,
  spread_template_id uuid references spread_templates,  -- nullable
  photo_url text,       -- nullable
  notes text            -- user's own reflection
)

-- Individual cards within a reading
reading_cards (
  id uuid primary key,
  reading_id uuid references readings,
  card_id uuid references cards,
  position_label text,  -- nullable if free-form reading
  orientation text,     -- 'upright' | 'reversed'
  ai_suggested boolean  -- was this identified by Claude vision?
)

-- Reflection entries (user notes + AI insights)
reflections (
  id uuid primary key,
  reading_id uuid references readings,
  text text,
  ai_generated boolean,
  created_at timestamptz
)
```

### PowerSync local schema

Mirror the Supabase tables above. PowerSync syncs per-user data (readings, reading_cards, reflections, spread_templates) down to local SQLite. The cards and decks tables are seeded locally at first launch and don't need sync.

---

## Key Patterns

### File size limit

No component or module file should exceed 200 lines. If it grows beyond that, split it.

### Component rules

- `/components` files: UI only. No API calls, no DB queries, no navigation.
- All data fetching happens in screen files (`/app`) or custom hooks (`/hooks`).
- Pass data down as props. Keep components dumb and reusable.

### Error handling

All async operations (DB queries, API calls) must be wrapped in try/catch. Errors should be surfaced to the user via a consistent toast/alert pattern, not swallowed silently.

### Loading states

Every screen that loads async data must handle three states explicitly: loading, error, and success. No screen should render with undefined data.

### TypeScript

Strict mode. No `any`. All API responses typed. PowerSync query results typed via the model definitions in `/db/models`.

### AI content

Any text generated by Claude must:

1. Be stored with `ai_generated: true` in the database
2. Be visually distinguished in the UI (different background, labeled "AI Perspective" or similar)
3. Never be presented as the app's voice — always framed as external input

### Orientation tracking

Every `reading_cards` record stores orientation as `'upright'` or `'reversed'`. Never infer orientation from anything else.

---

## Galaxy Rendering Notes

- Built with Three.js via expo-gl
- 78 stars always present; undrawn cards = very faint, very small point of light
- Each star: two concentric meshes — dark inner sphere (reversed count) + bright outer glow (upright count)
- Suit color map defined in `/constants/suitColors.ts`
- Spatial grouping: Major Arcana cluster at center, four suit clusters orbiting outward
- Interaction: drag to rotate (OrbitControls or manual gesture handler), tap to raycast and select star
- Camera fly-to animation on star tap using tween.js
- Star tap opens a bottom sheet with the card name and list of readings it appeared in

---

## Sync Strategy

- PowerSync handles all reads/writes through local SQLite
- App works fully offline; changes queue and sync when connected
- Supabase is never queried directly from the app for reading data (only for auth and image uploads)
- Image uploads (reading photos) go directly to Supabase Storage and are not part of the PowerSync sync

---

## Environment Variables

```
EXPO_PUBLIC_SUPABASE_URL=
EXPO_PUBLIC_SUPABASE_ANON_KEY=
EXPO_PUBLIC_POWERSYNC_URL=
ANTHROPIC_API_KEY=        # server-side only, never in client bundle
```

Note: The Anthropic API key must never be exposed in the client. Claude API calls must be proxied through a Supabase Edge Function.

---

## Development Notes

- Use Expo development builds (not Expo Go) — PowerSync requires native modules
- Test camera features on real device; simulator has no camera
- Run `npx tsc --noEmit` to check types before ending a CC session
- The 78-card seed data lives in `/constants/rwsCards.ts` and is inserted on first launch
