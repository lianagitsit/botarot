// Suit color map for the Galaxy visualization — used in Task 14
export const SUIT_COLORS = {
  major: '#FFD700',    // gold/white for Major Arcana
  cups: '#4A90D9',     // blue
  wands: '#E8732A',    // orange
  swords: '#C0C0C0',   // silver
  pentacles: '#4CAF50', // green
} as const;

export type Suit = keyof typeof SUIT_COLORS;
