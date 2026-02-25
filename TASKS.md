# Tarot Tracker — Implementation Tasks

Tasks are designed to be completed one per Claude Code session. Each task is bounded, testable, and builds on the previous. Do not skip ahead — later tasks assume earlier ones are complete.

At the end of each session, mark the task complete and add a NOTES section with anything that deviated from the plan, decisions made, or gotchas for future tasks.

---

## Phase 1: Foundation

### Task 01: Project Scaffolding ✓ COMPLETE

**Goal:** Initialize the Expo project with the correct structure, dependencies, and configuration.

**Steps:**

- Create new Expo project with TypeScript template
- Install core dependencies: expo-router, supabase-js, powersync React Native SDK, three.js, expo-gl, expo-camera, expo-image-picker
- Create the full folder structure defined in ARCHITECTURE.md (empty index files are fine)
- Set up `.env` file with placeholder keys
- Configure `tsconfig.json` for strict mode
- Confirm the app boots in the iOS simulator with no errors

**Do NOT:**

- Write any screens or UI beyond the default
- Set up Supabase or PowerSync accounts yet (just install the packages)
- Seed any data

---

### Task 02: Supabase Setup ✓ COMPLETE

**Goal:** Configure Supabase project and run migrations to create the database schema.

**Steps:**

- Create Supabase project (done outside CC, but CC writes the migration files)
- Write SQL migration files for all tables in ARCHITECTURE.md: decks, cards, spread_templates, readings, reading_cards, reflections
- Write the RLS policies: users can only read/write their own data
- Write the seed SQL for the default RWS deck (one row in `decks`)
- Document the Supabase project URL and anon key placeholder in `.env.example`
- Write a `/src/services/supabase.ts` client file with typed helpers for auth

**Do NOT:**

- Set up PowerSync yet
- Write any UI
- Seed the 78 cards yet (that's Task 03)

---

### Task 03: Card Seed Data

**Goal:** Create the static RWS card data and seed it into the database.

**Steps:**

- Create `/src/constants/rwsCards.ts` with all 78 RWS cards as a typed array, including: name, suit, arcana, number, meaning_upright, meaning_reversed
- Write a seed script that inserts all 78 cards into Supabase `cards` table under the default RWS deck
- Write a local seed function that populates the PowerSync local SQLite on first app launch (check for existence first, don't re-seed)
- Confirm all 78 cards are present with correct suit/arcana classification

**Do NOT:**

- Touch any UI
- Set up PowerSync sync yet (local seed only)

---

### Task 04: PowerSync Setup

**Goal:** Configure PowerSync to sync user data between Supabase and the local SQLite database.

**Steps:**

- Create PowerSync project and connect it to Supabase (done outside CC, but CC writes the integration code)
- Write the PowerSync schema in `/src/db/schema.ts` mirroring the Supabase tables
- Write the `SupabaseConnector` implementing `PowerSyncBackendConnector`
- Wrap the app in the PowerSync provider
- Write model files in `/src/db/models/` for Reading, ReadingCard, SpreadTemplate, Reflection
- Confirm sync works: create a test reading in Supabase dashboard, verify it appears locally

**Do NOT:**

- Write any screens yet
- Implement auth UI (hardcode a test user ID temporarily if needed)

---

### Task 05: Auth Flow

**Goal:** Implement magic link email auth via Supabase.

**Steps:**

- Create a simple auth screen: email input + "Send magic link" button
- Handle the deep link callback that completes sign-in
- Wrap the app in an auth gate: unauthenticated users see the auth screen, authenticated users see the main app
- Store session in Supabase's built-in session management
- Connect the authenticated user ID to PowerSync so sync is scoped to the correct user

**Do NOT:**

- Build any main app screens yet
- Handle edge cases like expired links beyond a simple error message

---

## Phase 2: Core Journal

### Task 06: Navigation Shell

**Goal:** Build the app's navigation structure with placeholder screens.

**Steps:**

- Set up Expo Router tab navigator with two tabs: Journal and Galaxy
- Create placeholder screen files for all routes defined in ARCHITECTURE.md
- Journal tab shows "No readings yet" empty state
- Galaxy tab shows "Galaxy coming soon" placeholder
- Reading detail and new reading routes exist but show placeholders
- Confirm navigation between all routes works

**Do NOT:**

- Build any real screen content yet
- Connect to the database

---

### Task 07: Reading List Screen

**Goal:** The Journal tab shows a list of the user's readings from the local database.

**Steps:**

- Query readings from PowerSync local DB, ordered by created_at descending
- Each list item shows: date, spread template name (if any), first 3 card names, truncated notes
- Empty state with a prompt to create the first reading
- Tapping a reading navigates to `/reading/[id]`
- "+ New Reading" button navigates to `/reading/new`
- Loading and error states handled

**Do NOT:**

- Build the reading detail or new reading screens yet
- Implement real-time updates beyond what PowerSync provides automatically

---

### Task 08: Manual Card Entry Screen

**Goal:** A screen where users can enter cards for a reading manually.

**Steps:**

- Screen accepts optional `spreadTemplateId` and `readingId` params
- If a spread template is provided, show each position as a labeled slot
- If no template, show a free-form list with an "Add card" button (max 78)
- Each card slot has: card picker (searchable list of all 78 RWS cards), orientation toggle (upright/reversed)
- "AI Suggested" badge shown on slots pre-populated by the vision API (badge only — don't implement the AI pre-population yet)
- Save button writes all cards to `reading_cards` in local DB
- Validation: all slots must have a card selected before saving

**Do NOT:**

- Implement the camera or AI vision flow (Task 11)
- Implement spread template creation (Task 13)
- Pre-populate any slots with AI data

---

### Task 09: New Reading Flow

**Goal:** The entry point for creating a new reading.

**Steps:**

- Screen offers two choices: "Use a spread template" or "Free-form reading"
- "Use a spread template" shows a list of saved templates to choose from (empty state if none exist)
- Both paths lead to the card entry screen (Task 08) with appropriate params
- After saving cards, user is taken to the reading detail screen
- A new Reading record is created in local DB when this flow starts (so reading_id exists before card entry)

**Do NOT:**

- Build spread template creation yet (Task 13)
- Implement the camera flow (Task 11)

---

### Task 10: Reading Detail Screen

**Goal:** View a completed reading with all its cards and reflections.

**Steps:**

- Show: date, spread template name, photo (if present), all cards in their positions with orientation, user's notes, AI-generated reflections (if any, clearly labeled)
- "Add reflection" button opens a text input to add a personal note
- "Explore with AI" button visible on each card (tapping it is a no-op for now — implement in Task 15)
- Edit button allows returning to the card entry screen to correct cards
- Delete reading with confirmation

**Do NOT:**

- Implement the "Explore with AI" functionality (Task 15)
- Implement photo display beyond a placeholder (photo upload is Task 12)

---

## Phase 3: Camera & AI Vision

### Task 11: Camera Capture Flow

**Goal:** Users can take a photo of a physical spread and attach it to a reading.

**Steps:**

- Add camera capture option to the new reading flow (before card entry)
- Use `expo-camera` to take a photo
- Photo is displayed for confirmation ("Use this photo?" / retake)
- On confirm, photo is uploaded to Supabase Storage and the URL saved to the Reading record
- Navigate to card entry screen after photo is confirmed
- Camera permission handling with graceful fallback to manual entry

**Do NOT:**

- Send the photo to Claude yet (Task 12)
- This task is camera capture and upload only

---

### Task 12: Claude Vision Card Recognition

**Goal:** Use Claude's vision API to identify cards in a photo and pre-populate the card entry screen.

**Steps:**

- Write a Supabase Edge Function that accepts an image URL and returns identified cards as JSON: `[{ cardName, orientation, positionInImage }]`
- The Edge Function calls Claude's vision API with a prompt that asks it to identify all tarot cards visible, their orientations, and their approximate positions
- Match returned card names against the known 78 RWS cards (fuzzy match tolerated, exact match preferred)
- Pre-populate the card entry screen with matched cards marked as `ai_suggested: true`
- If a card name can't be matched, leave that slot blank for manual entry
- Show a loading state while the Edge Function runs
- If the call fails entirely, fall through to blank manual entry with an error toast

**Do NOT:**

- Attempt to infer spread template or position labels from the image
- Auto-save anything — user must still confirm all cards

---

## Phase 4: Spread Templates

### Task 13: Spread Template Creation

**Goal:** Users can create and save named spread templates with position labels.

**Steps:**

- New template form: name, description, and a position builder
- Position builder: user taps on a canvas to place positions, then labels each one
- Positions stored as relative coordinates (0-1 range) so they're display-size agnostic
- Save to `spread_templates` in local DB
- Template list screen (accessible from new reading flow)
- Edit and delete template

**Do NOT:**

- Implement Pinterest/image import for templates (explicitly deferred)

---

## Phase 5: Galaxy Visualization

### Task 14: Galaxy — Static Render

**Goal:** Render all 78 stars in 3D space with correct colors and groupings. No interaction yet.

**Steps:**

- Set up Three.js scene in expo-gl on the galaxy screen
- Position 78 stars in 3D space: Major Arcana cluster at center, four suit clusters orbiting outward (use deterministic positioning, not random)
- Each star rendered as two concentric spheres: dark inner (reversed), bright outer (upright)
- All stars start at minimum size (no reading data yet — that's Task 15)
- Suit color map from `/constants/suitColors.ts`
- Faint ambient starfield in background for atmosphere
- Drag gesture to rotate the scene (OrbitControls or manual)

**Do NOT:**

- Connect to real reading data yet
- Implement tap interaction yet

---

### Task 15: Galaxy — Live Data + Interaction

**Goal:** Stars reflect real reading history. Tapping a star navigates to card detail.

**Steps:**

- Query `reading_cards` aggregated by card_id and orientation to get upright/reversed counts per card
- Map counts to star sizes: inner sphere radius = f(reversed count), outer glow radius = f(upright count)
- Implement tap detection via raycasting
- Tapping a star triggers camera fly-to animation (tween.js) then opens a bottom sheet
- Bottom sheet shows: card name, suit, total appearances, list of readings it appeared in
- Tapping a reading in the list navigates to `/reading/[id]`
- Galaxy re-renders when new readings are added (reactive query)

**Do NOT:**

- Build the full card detail screen yet (Task 16)

---

### Task 16: Card Detail Screen

**Goal:** A dedicated screen for a single card showing its history across all readings.

**Steps:**

- Accessible from galaxy bottom sheet ("View full card history")
- Shows card name, suit, arcana, total upright and reversed counts
- Full chronological list of readings the card appeared in, with orientation each time
- Tapping a reading navigates to `/reading/[id]`

---

## Phase 6: AI Card Insights

### Task 17: "Explore with AI" Feature

**Goal:** Users can tap any card in a reading to get AI-generated insights.

**Steps:**

- Wire up the "Explore with AI" button on each card in the reading detail screen (was a no-op in Task 10)
- Calls a Supabase Edge Function with: card name, orientation, position label (if any), spread name (if any)
- Edge Function calls Claude Messages API with a prompt asking for: card meaning in this orientation, relevance to this position, symbolic details worth reflecting on
- Response displayed in a bottom sheet, clearly labeled "AI Perspective"
- Saved as a Reflection record with `ai_generated: true` linked to the reading
- Loading state while waiting for response
- Error handling if the call fails

**Do NOT:**

- Implement full spread interpretation (explicitly v2)
- Auto-trigger this — user must always tap to request it

---

## Phase 7: Polish

### Task 18: Visual Design Pass

**Goal:** Consistent, calm visual language across the app.

**Steps:**

- Define a theme: colors, typography, spacing, border radius in a `/constants/theme.ts` file
- Apply consistently across all screens
- Dark mode as default (suits the galaxy aesthetic)
- Ensure AI-generated content has a visually distinct treatment on all screens

---

### Task 19: Error Handling & Edge Cases

**Goal:** The app handles unhappy paths gracefully.

**Steps:**

- Offline banner when device has no connectivity
- Retry logic for failed Claude API calls
- Handling for empty states on all screens
- Handling for a reading with 0 cards (shouldn't happen, but defensively handle)
- TypeScript strict check: run `npx tsc --noEmit` and fix all errors

---

### Task 20: Development Build

**Goal:** App runs on a real iPhone via Expo development build.

**Steps:**

- Configure `eas.json` for development build profile
- Run `eas build --profile development --platform ios`
- Install on physical iPhone
- Test camera flow end-to-end on real device
- Verify PowerSync sync works on real device on a real network

---

## Notes Log

### Task 02 Notes

- No Supabase CLI / local dev setup — all migrations run directly against the hosted project via the Supabase SQL editor.
- Migration files live in `supabase/migrations/` following the `YYYYMMDDHHMMSS_description.sql` naming convention.
- `reading_cards` and `reflections` have no `user_id` column; their RLS policies gate access via a subquery on `readings.user_id`.
- The RWS deck seed uses a fixed UUID (`a0000000-0000-0000-0000-000000000001`) so Task 03 can reference it without a lookup.
- `src/types/database.ts` contains hand-written Supabase types (no CLI gen). Can be replaced with `supabase gen types` output later.
- `onAuthStateChange` returns a plain `() => void` unsubscribe rather than an object, for simpler hook cleanup.
- `npx tsc --noEmit` passes clean.

### Task 01 Notes

- `create-expo-app` refuses to run in a non-empty directory, so the project was scaffolded manually. All files match what the default template would generate for SDK 54.
- **Expo SDK 54** with react-native 0.81.5 and react 19.1.0.
- **Expo Router v6** (`~6.0.23`) — configured with `["expo-router", { "root": "src" }]` in app.json so routes live under `src/app/` as required by ARCHITECTURE.md.
- Package version corrections required after initial install: `react-native-safe-area-context` → `~5.6.0`, `@react-native-async-storage/async-storage` → `2.2.0`, `@types/react` → `~19.1.10`.
- App boots on device (iPhone 16e) via Expo Go with no errors. PowerSync will require a dev build (Task 20) but the package is installed.
- `npx tsc --noEmit` passes clean with strict mode.
