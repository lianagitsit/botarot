// Full 78-card Rider-Waite-Smith seed data — populated in Task 03
export type RWSCard = {
  name: string;
  suit: 'major' | 'cups' | 'wands' | 'swords' | 'pentacles';
  arcana: 'major' | 'minor';
  number: number;
  meaning_upright: string;
  meaning_reversed: string;
};

export const RWS_CARDS: RWSCard[] = [];
