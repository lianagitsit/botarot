# Tarot Tracker — Vision Document

## What This App Is

A personal tarot journaling app for serious readers who want to record their spreads, reflect on them over time, and visualize patterns in their card history. The app treats the reader's own intuition as the center of gravity — AI is available as a tool, never as an oracle.

## Core Philosophy

Tarot reading is a practice of developing personal intuition. The app should support that practice, not replace it. AI features are available on demand, framed as "another perspective" rather than answers. The experience of recording a reading, sitting with it, and returning to it later is the heart of the app.

## Target User

A single user (the developer) and a small circle of friends. Not a commercial product. No need to optimize for onboarding strangers or scale to thousands of users.

---

## Features

### Recording Spreads

Users can record a reading in two ways:

1. **Camera capture** — take a photo of a physical spread. The app sends the image to Claude's vision API, which identifies card names and orientations (upright/reversed) and pre-populates the card entry screen. The user must confirm or correct all AI-suggested identifications before saving.

2. **Manual entry** — enter cards directly without a photo. The card entry screen is the same in both flows; camera capture just pre-fills it.

**Spread Templates** store a layout — a named set of positions with relative coordinates (e.g. "Celtic Cross: Position 1 = Significator, Position 2 = Crossing Card..."). Templates are saved separately from readings and can be reused. If no template is selected, a reading is free-form with optional position labels.

**Deck support:** Rider-Waite-Smith only in v1. Schema designed to support additional decks later.

**Reversals:** Always tracked. Every card in every reading records its orientation.

### The Journal

A chronological list of all readings. Each reading shows:

- Date
- Spread template used (if any)
- Photo (if taken)
- Cards drawn
- User's written reflection
- Any AI-generated insights (clearly labeled as such)

### AI Features (v1 scope)

**Card-level assistance only.** On the reading detail screen, the user can tap any card to get:

- Traditional card meaning (upright or reversed)
- What this card might mean in this specific position
- Symbolic details worth reflecting on

This is available on demand via an "Explore with AI" button. It does not appear automatically. AI-generated content is always visually distinguished from the user's own notes.

**Explicitly deferred to v2:** Full spread interpretation, historical pattern analysis ("The Tower keeps appearing..."), cross-reading insights.

### The Galaxy Visualization

A 3D star map of all 78 cards in the Rider-Waite-Smith deck. Always shows all 78 stars — cards that have never been drawn appear as faint, tiny points of light.

**Visual encoding:**

- Each star has a dark core (reversed appearances) and a light halo (upright appearances)
- Core and halo scale independently based on frequency
- Stars are colored by suit: Major Arcana = gold/white, Cups = blue, Wands = orange, Swords = silver, Pentacles = green
- Stars are grouped spatially by suit, with Major Arcana at the center

**Interaction:**

- Drag to rotate the galaxy in 3D
- Tap a star to fly the camera to it (animated)
- Star detail view shows list of readings the card has appeared in
- Tap a reading to open it in the journal

---

## What This App Is Not

- Not a card meaning reference library (though basic meanings power the AI feature)
- Not a social or sharing platform (v1)
- Not an AI reading service — the app never interprets a full spread automatically
- Not a commercial product

---

## Design Principles

1. **Reader's intuition first.** Prompts for the user's own reflection before offering AI perspective.
2. **AI is a tool, not a voice.** AI content is always visually distinct and clearly labeled.
3. **The data accumulates meaning over time.** The galaxy should feel like it's alive and growing with use.
4. **Calm and considered.** The visual aesthetic should feel like a journal, not a dashboard.
