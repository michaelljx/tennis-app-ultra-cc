import { simulateNetwork } from './_helpers';
import type { UserProfile } from '@/types';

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
  return simulateNetwork(mockCurrentUser);
}
