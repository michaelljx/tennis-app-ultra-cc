// ============================================================
// Supabase Database Types — Tennis App
// Maps to Supabase table schemas. Service layer converts
// these DB rows into frontend types from types/index.ts.
// ============================================================

export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[];

export interface Database {
  public: {
    Tables: {
      users: {
        Row: UsersRow;
        Insert: UsersInsert;
        Update: UsersUpdate;
      };
      posts: {
        Row: PostsRow;
        Insert: PostsInsert;
        Update: PostsUpdate;
      };
      events: {
        Row: EventsRow;
        Insert: EventsInsert;
        Update: EventsUpdate;
      };
      event_participants: {
        Row: EventParticipantsRow;
        Insert: EventParticipantsInsert;
        Update: EventParticipantsUpdate;
      };
      training_sessions: {
        Row: TrainingSessionsRow;
        Insert: TrainingSessionsInsert;
        Update: TrainingSessionsUpdate;
      };
      session_metrics: {
        Row: SessionMetricsRow;
        Insert: SessionMetricsInsert;
        Update: SessionMetricsUpdate;
      };
      media_sessions: {
        Row: MediaSessionsRow;
        Insert: MediaSessionsInsert;
        Update: MediaSessionsUpdate;
      };
      media_clips: {
        Row: MediaClipsRow;
        Insert: MediaClipsInsert;
        Update: MediaClipsUpdate;
      };
      media_photos: {
        Row: MediaPhotosRow;
        Insert: MediaPhotosInsert;
        Update: MediaPhotosUpdate;
      };
      notifications: {
        Row: NotificationsRow;
        Insert: NotificationsInsert;
        Update: NotificationsUpdate;
      };
      subscriptions: {
        Row: SubscriptionsRow;
        Insert: SubscriptionsInsert;
        Update: SubscriptionsUpdate;
      };
      social_relations: {
        Row: SocialRelationsRow;
        Insert: SocialRelationsInsert;
        Update: SocialRelationsUpdate;
      };
    };
    Views: Record<string, never>;
    Functions: Record<string, never>;
    Enums: {
      event_type: 'SINGLE' | 'DOUBLES' | 'TRAINING';
      event_status: 'Active' | 'Completed' | 'Cancelled' | 'Pending' | 'Confirmed';
      notification_category: 'system' | 'activity' | 'personal';
      subscription_tier: 'free' | 'pro';
      subscription_status: 'active' | 'cancelled' | 'expired' | 'trial';
      social_relation_type: 'following' | 'follower' | 'friend';
      social_relation_status: 'active' | 'pending';
      media_type: 'image' | 'video';
    };
  };
}

// --- Users ---

export interface UsersRow {
  id: string;
  email: string;
  name: string;
  avatar: string;
  ntrp_level: string;
  location: string;
  bio: string | null;
  is_pro: boolean;
  created_at: string;
  updated_at: string | null;
}

export type UsersInsert = Omit<UsersRow, 'created_at' | 'updated_at'> & {
  created_at?: string;
  updated_at?: string | null;
};

export type UsersUpdate = Partial<UsersInsert>;

// --- Posts ---

export interface PostsRow {
  id: string;
  user_id: string;
  content: string;
  media_url: string | null;
  media_type: 'image' | 'video' | null;
  likes: number;
  comments: number;
  created_at: string;
}

export type PostsInsert = Omit<PostsRow, 'id' | 'created_at' | 'likes' | 'comments'> & {
  id?: string;
  created_at?: string;
  likes?: number;
  comments?: number;
};

export type PostsUpdate = Partial<PostsInsert>;

// --- Events ---

export interface EventsRow {
  id: number;
  title: string;
  location: string;
  time: string;
  level: string;
  spots: string;
  organizer_id: string;
  type: 'SINGLE' | 'DOUBLES' | 'TRAINING';
  distance: number;
  match_score: number;
  status: 'Active' | 'Completed' | 'Cancelled' | 'Pending' | 'Confirmed';
  description: string | null;
  created_at: string;
}

export type EventsInsert = Omit<EventsRow, 'id' | 'created_at' | 'match_score'> & {
  id?: number;
  created_at?: string;
  match_score?: number;
};

export type EventsUpdate = Partial<EventsInsert>;

// --- Event Participants ---

export interface EventParticipantsRow {
  id: string;
  event_id: number;
  user_id: string;
  joined_at: string;
}

export type EventParticipantsInsert = Omit<EventParticipantsRow, 'id' | 'joined_at'> & {
  id?: string;
  joined_at?: string;
};

export type EventParticipantsUpdate = Partial<EventParticipantsInsert>;

// --- Training Sessions ---

export interface TrainingSessionsRow {
  id: string;
  user_id: string;
  date: string;
  type: string;
  duration: string;
  score: number;
  image: string;
  created_at: string;
}

export type TrainingSessionsInsert = Omit<TrainingSessionsRow, 'id' | 'created_at'> & {
  id?: string;
  created_at?: string;
};

export type TrainingSessionsUpdate = Partial<TrainingSessionsInsert>;

// --- Session Metrics ---

export interface SessionMetricsRow {
  id: string;
  session_id: string;
  swings: number;
  perfect_percentage: number;
  shot_stability: number | null;
  footwork_stability: number | null;
  calories: number;
  heart_rate: number;
  distance: number;
}

export type SessionMetricsInsert = Omit<SessionMetricsRow, 'id'> & {
  id?: string;
};

export type SessionMetricsUpdate = Partial<SessionMetricsInsert>;

// --- Media Sessions ---

export interface MediaSessionsRow {
  id: string;
  user_id: string;
  date: string;
  duration: string;
  type: string;
  created_at: string;
}

export type MediaSessionsInsert = Omit<MediaSessionsRow, 'id' | 'created_at'> & {
  id?: string;
  created_at?: string;
};

export type MediaSessionsUpdate = Partial<MediaSessionsInsert>;

// --- Media Clips ---

export interface MediaClipsRow {
  id: string;
  session_id: string;
  title: string;
  subtitle: string;
  count: string;
  thumbnail: string;
  is_main: boolean;
  likes: number;
  comments: number;
  icon: string | null;
}

export type MediaClipsInsert = Omit<MediaClipsRow, 'id'> & {
  id?: string;
};

export type MediaClipsUpdate = Partial<MediaClipsInsert>;

// --- Media Photos ---

export interface MediaPhotosRow {
  id: string;
  session_id: string;
  url: string;
}

export type MediaPhotosInsert = Omit<MediaPhotosRow, 'id'> & {
  id?: string;
};

export type MediaPhotosUpdate = Partial<MediaPhotosInsert>;

// --- Notifications ---

export interface NotificationsRow {
  id: string;
  user_id: string;
  category: 'system' | 'activity' | 'personal';
  title: string;
  content: string;
  is_read: boolean;
  created_at: string;
}

export type NotificationsInsert = Omit<NotificationsRow, 'id' | 'created_at' | 'is_read'> & {
  id?: string;
  created_at?: string;
  is_read?: boolean;
};

export type NotificationsUpdate = Partial<NotificationsInsert>;

// --- Subscriptions ---

export interface SubscriptionsRow {
  id: string;
  user_id: string;
  tier: 'free' | 'pro';
  status: 'active' | 'cancelled' | 'expired' | 'trial';
  price: number;
  billing_cycle: 'monthly' | 'yearly';
  next_billing_date: string;
  payment_type: 'card' | 'apple_pay';
  payment_last4: string;
}

export type SubscriptionsInsert = Omit<SubscriptionsRow, 'id'> & {
  id?: string;
};

export type SubscriptionsUpdate = Partial<SubscriptionsInsert>;

// --- Social Relations ---

export interface SocialRelationsRow {
  id: string;
  user_id: string;
  target_user_id: string;
  type: 'following' | 'follower' | 'friend';
  status: 'active' | 'pending';
  created_at: string;
}

export type SocialRelationsInsert = Omit<SocialRelationsRow, 'id' | 'created_at'> & {
  id?: string;
  created_at?: string;
};

export type SocialRelationsUpdate = Partial<SocialRelationsInsert>;
