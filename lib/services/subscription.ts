import { simulateNetwork, isMockMode } from './_helpers';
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
  if (isMockMode()) return simulateNetwork(mockSubscription);

  // Uses browser client; will switch to server client after Phase 3C RSC conversion
  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return mockSubscription;

  const { data } = await supabase
    .from('subscriptions')
    .select('*')
    .eq('user_id', user.id)
    .single();

  if (!data) return mockSubscription;

  type SubRow = {
    id: string;
    tier: SubscriptionPlan['tier'];
    status: SubscriptionPlan['status'];
    price: number;
    billing_cycle: 'monthly' | 'yearly';
    next_billing_date: string;
    payment_type: 'card' | 'apple_pay';
    payment_last4: string;
  };
  const row = data as unknown as SubRow;

  return {
    id: row.id,
    tier: row.tier,
    status: row.status,
    price: row.price,
    billingCycle: row.billing_cycle,
    nextBillingDate: row.next_billing_date,
    paymentMethod: { type: row.payment_type, last4: row.payment_last4 },
  };
}

export async function getProBenefits(): Promise<string[]> {
  // Pro benefits are static — no DB query needed
  if (isMockMode()) return simulateNetwork(mockProBenefits);
  return mockProBenefits;
}
