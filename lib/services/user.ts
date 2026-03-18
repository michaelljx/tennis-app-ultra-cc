import { simulateNetwork, isMockMode } from './_helpers';
import type { SocialUser, ActivityCalendarData } from '@/types';

const mockSocialUsers: SocialUser[] = Array.from({ length: 8 }, (_, i) => ({
  id: `user-${i + 1}`,
  name: `User ${i + 1}`,
  avatar: `https://picsum.photos/seed/social${i + 1}/100/100`,
  ntrpLevel: `${3 + (i % 3)}.0`,
}));

const mockActivityCalendar: ActivityCalendarData = {
  weekStreak: 0,
  activeDayIndices: [32, 36],
};

const mockUserPosts: string[] = [1, 2, 3, 4, 5, 6].map(
  (i) => `https://picsum.photos/seed/post${i}/200/200`
);

export async function getSocialUsers(type: 'following' | 'followers' | 'friends'): Promise<SocialUser[]> {
  if (isMockMode()) {
    const users = mockSocialUsers.map((u) => ({
      ...u,
      avatar: `https://picsum.photos/seed/${type}${u.id.split('-')[1]}/100/100`,
    }));
    return simulateNetwork(users);
  }

  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return [];

  const { data } = await supabase
    .from('social_relations')
    .select('target_user_id, users!social_relations_target_user_id_fkey(id, name, avatar, ntrp_level)')
    .eq('user_id', user.id)
    .eq('type', type)
    .eq('status', 'active');

  if (!data) return [];

  type RelationRow = { users: { id: string; name: string; avatar: string; ntrp_level: string } };
  return (data as unknown as RelationRow[]).map((r) => ({
    id: r.users.id,
    name: r.users.name,
    avatar: r.users.avatar,
    ntrpLevel: r.users.ntrp_level,
  }));
}

export async function getUserPosts(): Promise<string[]> {
  if (isMockMode()) return simulateNetwork(mockUserPosts);

  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return [];

  const { data } = await supabase
    .from('posts')
    .select('media_url')
    .eq('user_id', user.id)
    .not('media_url', 'is', null)
    .order('created_at', { ascending: false })
    .limit(12);

  if (!data) return [];
  type PostRow = { media_url: string | null };
  return (data as unknown as PostRow[]).map((p) => p.media_url ?? '').filter(Boolean);
}

export async function getActivityCalendar(): Promise<ActivityCalendarData> {
  if (isMockMode()) return simulateNetwork(mockActivityCalendar);

  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return mockActivityCalendar;

  const now = new Date();
  const yearStart = new Date(now.getFullYear(), 0, 1);

  const { data } = await supabase
    .from('training_sessions')
    .select('date')
    .eq('user_id', user.id)
    .gte('date', yearStart.toISOString().split('T')[0]);

  if (!data) return mockActivityCalendar;

  type SessionDateRow = { date: string };
  const activeDays = (data as unknown as SessionDateRow[]).map((s) => {
    const d = new Date(s.date);
    return Math.floor((d.getTime() - yearStart.getTime()) / (1000 * 60 * 60 * 24));
  });

  // Calculate week streak
  const today = Math.floor((now.getTime() - yearStart.getTime()) / (1000 * 60 * 60 * 24));
  let streak = 0;
  for (let i = 0; i < 7; i++) {
    if (activeDays.includes(today - i)) streak++;
    else break;
  }

  return {
    weekStreak: streak,
    activeDayIndices: [...new Set(activeDays)],
  };
}
