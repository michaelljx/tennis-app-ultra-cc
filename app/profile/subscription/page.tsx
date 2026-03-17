'use client';

import { useCallback } from 'react';
import { ArrowLeft, Check, ShieldCheck, CreditCard, Calendar, Zap, AlertCircle } from 'lucide-react';
import Link from 'next/link';
import { PageTransition, StaggerItem } from '@/components/PageTransition';
import { useAsync } from '@/hooks/use-async';
import { getSubscription, getProBenefits } from '@/lib/services/subscription';

export default function SubscriptionPage() {
  const fetchSub = useCallback(() => getSubscription(), []);
  const fetchBenefits = useCallback(() => getProBenefits(), []);
  const { data: subscription, loading: subLoading } = useAsync(fetchSub);
  const { data: benefits, loading: benefitsLoading } = useAsync(fetchBenefits);

  return (
    <PageTransition className="flex flex-col min-h-screen pb-24">
      {/* Header */}
      <header className="sticky top-0 z-50 bg-base/80 backdrop-blur-md border-b border-contrast/5 px-4 py-4 flex items-center gap-4">
        <Link href="/profile" className="w-10 h-10 rounded-full bg-surface border border-contrast/5 flex items-center justify-center hover:bg-contrast/5 transition-colors">
          <ArrowLeft size={20} />
        </Link>
        <h1 className="text-xl font-bold uppercase tracking-tight">Subscription</h1>
      </header>

      <div className="p-4 flex flex-col gap-6">
        <StaggerItem>
          {/* Current Plan Card */}
          <div className="bg-surface rounded-[24px] p-6 shadow-sm border border-contrast/5 relative overflow-hidden">
            <div className="absolute top-0 right-0 w-32 h-32 bg-premium/10 rounded-full blur-3xl -mr-10 -mt-10" />

            <div className="flex items-center gap-3 mb-6 relative">
              <div className="w-12 h-12 rounded-full bg-premium/10 flex items-center justify-center">
                <ShieldCheck size={24} className="text-premium" />
              </div>
              <div>
                <h2 className="text-2xl font-bold">TennisAI Pro</h2>
                <span className="text-sm font-bold text-premium uppercase tracking-wider">Active Plan</span>
              </div>
            </div>

            {subLoading ? (
              <div className="flex flex-col gap-4 mb-6 relative animate-pulse">
                {[1, 2, 3].map((i) => (
                  <div key={i} className="flex items-center justify-between py-3 border-b border-contrast/5">
                    <div className="h-4 bg-contrast/10 rounded w-1/3" />
                    <div className="h-4 bg-contrast/10 rounded w-1/4" />
                  </div>
                ))}
              </div>
            ) : subscription && (
              <div className="flex flex-col gap-4 mb-6 relative">
                <div className="flex items-center justify-between py-3 border-b border-contrast/5">
                  <div className="flex items-center gap-3 text-secondary">
                    <Calendar size={18} />
                    <span className="text-sm">Next billing date</span>
                  </div>
                  <span className="font-bold">{new Date(subscription.nextBillingDate).toLocaleDateString('en-US', { day: 'numeric', month: 'short', year: 'numeric' })}</span>
                </div>
                <div className="flex items-center justify-between py-3 border-b border-contrast/5">
                  <div className="flex items-center gap-3 text-secondary">
                    <CreditCard size={18} />
                    <span className="text-sm">Payment method</span>
                  </div>
                  <div className="flex items-center gap-2">
                    <span className="font-bold">&bull;&bull;&bull;&bull; {subscription.paymentMethod.last4}</span>
                  </div>
                </div>
                <div className="flex items-center justify-between py-3">
                  <div className="flex items-center gap-3 text-secondary">
                    <Zap size={18} />
                    <span className="text-sm">Billing cycle</span>
                  </div>
                  <span className="font-bold">{subscription.billingCycle === 'monthly' ? 'Monthly' : 'Yearly'} (${subscription.price})</span>
                </div>
              </div>
            )}

            <div className="flex gap-3 relative">
              <button className="flex-1 bg-premium hover:bg-premium/80 transition-colors text-base font-bold py-3.5 rounded-xl">
                Update Payment
              </button>
              <button className="flex-1 bg-contrast/5 hover:bg-contrast/10 transition-colors text-contrast font-bold py-3.5 rounded-xl">
                Cancel Plan
              </button>
            </div>
          </div>
        </StaggerItem>

        <StaggerItem>
          <h3 className="text-sm font-bold uppercase tracking-wider text-secondary mb-4 px-2">Pro Benefits</h3>
          <div className="bg-surface rounded-[20px] p-5 shadow-sm border border-contrast/5 flex flex-col gap-4">
            {benefitsLoading ? (
              [1, 2, 3, 4, 5].map((i) => (
                <div key={i} className="flex items-start gap-3 animate-pulse">
                  <div className="mt-0.5 w-5 h-5 rounded-full bg-contrast/10 shrink-0" />
                  <div className="h-4 bg-contrast/10 rounded w-3/4" />
                </div>
              ))
            ) : (
              benefits?.map((benefit, i) => (
                <div key={i} className="flex items-start gap-3">
                  <div className="mt-0.5 w-5 h-5 rounded-full bg-premium/10 flex items-center justify-center shrink-0">
                    <Check size={12} className="text-premium" />
                  </div>
                  <span className="text-sm font-medium leading-snug">{benefit}</span>
                </div>
              ))
            )}
          </div>
        </StaggerItem>

        <StaggerItem>
          <div className="flex items-start gap-3 p-4 bg-accent/10 text-accent rounded-[16px]">
            <AlertCircle size={20} className="shrink-0 mt-0.5" />
            <p className="text-xs leading-relaxed">
              Your subscription will automatically renew unless canceled at least 24 hours before the end of the current period.
            </p>
          </div>
        </StaggerItem>
      </div>
    </PageTransition>
  );
}
