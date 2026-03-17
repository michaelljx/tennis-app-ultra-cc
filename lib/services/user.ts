import { simulateNetwork } from './_helpers';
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
  // Return same mock users but with type-specific avatars
  const users = mockSocialUsers.map((u) => ({
    ...u,
    avatar: `https://picsum.photos/seed/${type}${u.id.split('-')[1]}/100/100`,
  }));
  return simulateNetwork(users);
}

export async function getUserPosts(): Promise<string[]> {
  return simulateNetwork(mockUserPosts);
}

export async function getActivityCalendar(): Promise<ActivityCalendarData> {
  return simulateNetwork(mockActivityCalendar);
}
