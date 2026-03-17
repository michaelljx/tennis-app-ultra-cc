'use server';

import { simulateNetwork, isMockMode } from './_helpers';
import type { UserProfile } from '@/types';
import type { UsersRow } from '@/types/database';

const mockCurrentUser: UserProfile = {
  id: 'user-001',
  email: 'michael@example.com',
  name: 'Michael Liu',
  avatar: 'https://picsum.photos/seed/michael/200',
  ntrpLevel: '4.0',
  location: 'Beijing',
  bio: 'Tennis enthusiast & data nerd',
  isPro: true,
  createdAt: '2025-01-15T00:00:00Z',
  stats: { totalSessions: 128, activeDays: 45, winRate: 68 },
  followingCount: 128,
  followersCount: 892,
  friendsCount: 45,
  weekStreak: 0,
  subscriptionPlan: {
    id: 'sub-001',
    tier: 'pro',
    status: 'active',
    price: 9.99,
    billingCycle: 'monthly',
    nextBillingDate: '2026-04-15',
    paymentMethod: { type: 'card', last4: '4242' },
  },
};

export async function getCurrentUser(): Promise<UserProfile> {
  if (isMockMode()) {
    return simulateNetwork(mockCurrentUser);
  }

  const { createClient } = await import('@/lib/supabase/server');
  const supabase = await createClient();

  const {
    data: { user },
    error: authError,
  } = await supabase.auth.getUser();

  if (authError || !user) {
    throw new Error('Not authenticated');
  }

  const { data: profileData } = await supabase
    .from('users')
    .select('*')
    .eq('id', user.id)
    .single();

  const profile = profileData as UsersRow | null;

  if (!profile) {
    // Fall back to auth metadata if profile row not found
    return {
      id: user.id,
      email: user.email ?? '',
      name: user.user_metadata?.full_name ?? user.email ?? 'Unknown',
      avatar: user.user_metadata?.avatar_url ?? '',
      ntrpLevel: '3.5',
      location: '',
      bio: '',
      isPro: false,
      createdAt: user.created_at,
      stats: { totalSessions: 0, activeDays: 0, winRate: 0 },
      followingCount: 0,
      followersCount: 0,
      friendsCount: 0,
      weekStreak: 0,
      subscriptionPlan: null,
    };
  }

  return {
    id: profile.id,
    email: profile.email,
    name: profile.name,
    avatar: profile.avatar,
    ntrpLevel: profile.ntrp_level,
    location: profile.location,
    bio: profile.bio ?? undefined,
    isPro: profile.is_pro,
    createdAt: profile.created_at,
    updatedAt: profile.updated_at ?? undefined,
    stats: { totalSessions: 0, activeDays: 0, winRate: 0 },
    followingCount: 0,
    followersCount: 0,
    friendsCount: 0,
    weekStreak: 0,
    subscriptionPlan: null,
  };
}

export async function signIn(): Promise<void> {
  if (isMockMode()) return;

  const { createClient } = await import('@/lib/supabase/server');
  const { headers } = await import('next/headers');
  const { redirect } = await import('next/navigation');

  const supabase = await createClient();
  const headersList = await headers();
  const origin = headersList.get('origin') ?? '';

  const { data, error } = await supabase.auth.signInWithOAuth({
    provider: 'google',
    options: {
      redirectTo: `${origin}/auth/callback`,
    },
  });

  if (error) throw error;
  if (data.url) redirect(data.url);
}

export async function signOut(): Promise<void> {
  if (isMockMode()) return;

  const { createClient } = await import('@/lib/supabase/server');
  const { redirect } = await import('next/navigation');

  const supabase = await createClient();
  await supabase.auth.signOut();
  redirect('/login');
}
