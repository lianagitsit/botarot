// Hand-written Supabase database types — kept in sync with the SQL migrations.
// Generated types (via `supabase gen types`) can replace this file once the
// Supabase CLI is wired up in a later task.

// Matches the jsonb positions column in spread_templates.
export type SpreadPosition = {
  id: string;
  label: string;
  x: number; // relative 0–1
  y: number; // relative 0–1
};

export type Database = {
  public: {
    Tables: {
      decks: {
        Row: {
          id: string;
          name: string;
          description: string | null;
          is_default: boolean;
        };
        Insert: {
          id?: string;
          name: string;
          description?: string | null;
          is_default?: boolean;
        };
        Update: {
          id?: string;
          name?: string;
          description?: string | null;
          is_default?: boolean;
        };
      };
      cards: {
        Row: {
          id: string;
          deck_id: string;
          name: string;
          suit: 'major' | 'cups' | 'wands' | 'swords' | 'pentacles';
          arcana: 'major' | 'minor';
          number: number;
          meaning_upright: string;
          meaning_reversed: string;
        };
        Insert: {
          id?: string;
          deck_id: string;
          name: string;
          suit: 'major' | 'cups' | 'wands' | 'swords' | 'pentacles';
          arcana: 'major' | 'minor';
          number: number;
          meaning_upright: string;
          meaning_reversed: string;
        };
        Update: {
          id?: string;
          deck_id?: string;
          name?: string;
          suit?: 'major' | 'cups' | 'wands' | 'swords' | 'pentacles';
          arcana?: 'major' | 'minor';
          number?: number;
          meaning_upright?: string;
          meaning_reversed?: string;
        };
      };
      spread_templates: {
        Row: {
          id: string;
          user_id: string;
          name: string;
          description: string | null;
          source_image_url: string | null;
          positions: SpreadPosition[];
        };
        Insert: {
          id?: string;
          user_id: string;
          name: string;
          description?: string | null;
          source_image_url?: string | null;
          positions?: SpreadPosition[];
        };
        Update: {
          id?: string;
          user_id?: string;
          name?: string;
          description?: string | null;
          source_image_url?: string | null;
          positions?: SpreadPosition[];
        };
      };
      readings: {
        Row: {
          id: string;
          user_id: string;
          created_at: string;
          spread_template_id: string | null;
          photo_url: string | null;
          notes: string | null;
        };
        Insert: {
          id?: string;
          user_id: string;
          created_at?: string;
          spread_template_id?: string | null;
          photo_url?: string | null;
          notes?: string | null;
        };
        Update: {
          id?: string;
          user_id?: string;
          created_at?: string;
          spread_template_id?: string | null;
          photo_url?: string | null;
          notes?: string | null;
        };
      };
      reading_cards: {
        Row: {
          id: string;
          reading_id: string;
          card_id: string;
          position_label: string | null;
          orientation: 'upright' | 'reversed';
          ai_suggested: boolean;
        };
        Insert: {
          id?: string;
          reading_id: string;
          card_id: string;
          position_label?: string | null;
          orientation: 'upright' | 'reversed';
          ai_suggested?: boolean;
        };
        Update: {
          id?: string;
          reading_id?: string;
          card_id?: string;
          position_label?: string | null;
          orientation?: 'upright' | 'reversed';
          ai_suggested?: boolean;
        };
      };
      reflections: {
        Row: {
          id: string;
          reading_id: string;
          text: string;
          ai_generated: boolean;
          created_at: string;
        };
        Insert: {
          id?: string;
          reading_id: string;
          text: string;
          ai_generated?: boolean;
          created_at?: string;
        };
        Update: {
          id?: string;
          reading_id?: string;
          text?: string;
          ai_generated?: boolean;
          created_at?: string;
        };
      };
    };
  };
};
