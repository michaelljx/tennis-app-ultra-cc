import { simulateNetwork } from './_helpers';
import type { SubscriptionPlan } from '@/types';

const mockSubscription: SubscriptionPlan = {
  id: 'sub-001',
  tier: 'pro',
  status: 'active',
  price: 9.99,
  billingCycle: 'monthly',
  nextBillingDate: '2026-04-15',
  paymentMethod: { type: 'card', last4: '4242' },
};

const mockProBenefits: string[] = [
  'Unlimited AI posture analysis',
  'Advanced rally statistics & heatmaps',
  'Export videos in 4K 60fps',
  'Priority processing for session uploads',
  'Exclusive pro-level drills & tutorials',
];

export async function getSubscription(): Promise<SubscriptionPlan> {
  return simulateNetwork(mockSubscription);
}

export async function getProBenefits(): Promise<string[]> {
  return simulateNetwork(mockProBenefits);
}
