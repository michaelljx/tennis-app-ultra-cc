'use client';

import { ArrowLeft, Check, ShieldCheck, CreditCard, Calendar, Zap, AlertCircle } from 'lucide-react';
import Link from 'next/link';
import { PageTransition, StaggerItem } from '@/components/PageTransition';

export default function SubscriptionPage() {
  return (
    <PageTransition className="flex flex-col min-h-screen bg-bg-color pb-24">
      {/* Header */}
      <header className="sticky top-0 z-50 bg-bg-color/80 backdrop-blur-md border-b border-black/5 px-4 py-4 flex items-center gap-4">
        <Link href="/profile" className="w-10 h-10 rounded-full bg-white border border-black/10 flex items-center justify-center hover:bg-gray-50 transition-colors">
          <ArrowLeft size={20} />
        </Link>
        <h1 className="text-xl font-bold uppercase tracking-tight">Subscription</h1>
      </header>

      <div className="p-4 flex flex-col gap-6">
        <StaggerItem>
          {/* Current Plan Card */}
          <div className="bg-white rounded-[24px] p-6 shadow-sm border border-black/5 relative overflow-hidden">
            <div className="absolute top-0 right-0 w-32 h-32 bg-[#C25E3B]/10 rounded-full blur-3xl -mr-10 -mt-10" />
            
            <div className="flex items-center gap-3 mb-6 relative">
              <div className="w-12 h-12 rounded-full bg-[#C25E3B]/10 flex items-center justify-center">
                <ShieldCheck size={24} className="text-[#C25E3B]" />
              </div>
              <div>
                <h2 className="text-2xl font-bold">TennisAI Pro</h2>
                <span className="text-sm font-bold text-[#C25E3B] uppercase tracking-wider">Active Plan</span>
              </div>
            </div>

            <div className="flex flex-col gap-4 mb-6 relative">
              <div className="flex items-center justify-between py-3 border-b border-black/5">
                <div className="flex items-center gap-3 text-text-secondary">
                  <Calendar size={18} />
                  <span className="text-sm">Next billing date</span>
                </div>
                <span className="font-bold">15 Apr 2026</span>
              </div>
              <div className="flex items-center justify-between py-3 border-b border-black/5">
                <div className="flex items-center gap-3 text-text-secondary">
                  <CreditCard size={18} />
                  <span className="text-sm">Payment method</span>
                </div>
                <div className="flex items-center gap-2">
                  <span className="font-bold">•••• 4242</span>
                </div>
              </div>
              <div className="flex items-center justify-between py-3">
                <div className="flex items-center gap-3 text-text-secondary">
                  <Zap size={18} />
                  <span className="text-sm">Billing cycle</span>
                </div>
                <span className="font-bold">Monthly ($9.99)</span>
              </div>
            </div>

            <div className="flex gap-3 relative">
              <button className="flex-1 bg-[#C25E3B] hover:bg-[#A84F30] transition-colors text-white font-bold py-3.5 rounded-xl">
                Update Payment
              </button>
              <button className="flex-1 bg-gray-100 hover:bg-gray-200 transition-colors text-black font-bold py-3.5 rounded-xl">
                Cancel Plan
              </button>
            </div>
          </div>
        </StaggerItem>

        <StaggerItem>
          <h3 className="text-sm font-bold uppercase tracking-wider text-text-secondary mb-4 px-2">Pro Benefits</h3>
          <div className="bg-white rounded-[20px] p-5 shadow-sm border border-black/5 flex flex-col gap-4">
            {[
              'Unlimited AI posture analysis',
              'Advanced rally statistics & heatmaps',
              'Export videos in 4K 60fps',
              'Priority processing for session uploads',
              'Exclusive pro-level drills & tutorials'
            ].map((benefit, i) => (
              <div key={i} className="flex items-start gap-3">
                <div className="mt-0.5 w-5 h-5 rounded-full bg-[#C25E3B]/10 flex items-center justify-center shrink-0">
                  <Check size={12} className="text-[#C25E3B]" />
                </div>
                <span className="text-sm font-medium leading-snug">{benefit}</span>
              </div>
            ))}
          </div>
        </StaggerItem>

        <StaggerItem>
          <div className="flex items-start gap-3 p-4 bg-orange-50 text-orange-800 rounded-[16px]">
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
