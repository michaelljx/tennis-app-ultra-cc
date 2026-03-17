'use client';

import { Activity, TrendingUp, Zap, ChevronRight } from 'lucide-react';
import Image from 'next/image';
import Link from 'next/link';
import { PageTransition, StaggerItem } from '@/components/PageTransition';
import type { SessionCardData } from '@/types';

export default function DataPage() {
  return (
    <PageTransition className="flex flex-col gap-6 p-4 pb-24">
      {/* Header */}
      <StaggerItem>
        <header className="flex justify-between items-center py-2">
          <h1 className="text-2xl font-bold uppercase tracking-tight">Data Center</h1>
          <button className="bg-accent text-base text-xs font-bold uppercase px-4 py-2 rounded-full hover:bg-accent/80 transition-colors">
            Export
          </button>
        </header>
      </StaggerItem>

      {/* Main Stats Hero */}
      <StaggerItem>
        <div className="bg-surface rounded-[14px] p-6 text-contrast relative overflow-hidden border border-contrast/5">
          <div className="absolute inset-0 opacity-10 bg-[url('https://picsum.photos/seed/stats/800/400')] bg-cover mix-blend-overlay" />
          <div className="relative z-10">
            <div className="flex justify-between items-center mb-4">
              <h2 className="text-sm font-bold uppercase tracking-wider opacity-80">This Week</h2>
              <Link href="/data/this-week" className="text-xs font-bold uppercase opacity-80 hover:opacity-100 transition-opacity">
                Details
              </Link>
            </div>
            <div className="flex items-end justify-between mb-6">
              <div className="flex items-end gap-2">
                <span className="font-display text-6xl font-bold leading-none">1,240</span>
                <span className="text-lg font-mono opacity-80 mb-1">swings</span>
              </div>
              <div className="text-xs font-medium opacity-80 mb-2 bg-contrast/10 px-2 py-1 rounded-full">
                Beats 85%
              </div>
            </div>
            
            <div className="grid grid-cols-3 gap-4 border-t border-contrast/10 pt-4">
              <div>
                <p className="text-[10px] font-bold uppercase opacity-70 mb-1">Duration</p>
                <p className="font-mono text-xl font-bold">8.5h</p>
              </div>
              <div>
                <p className="text-[10px] font-bold uppercase opacity-70 mb-1">Distance</p>
                <p className="font-mono text-xl font-bold">4.2km</p>
              </div>
              <div>
                <p className="text-[10px] font-bold uppercase opacity-70 mb-1">Calories</p>
                <p className="font-mono text-xl font-bold">2,450<span className="text-xs">kcal</span></p>
              </div>
            </div>
          </div>
        </div>
      </StaggerItem>

      {/* AI Insights */}
      <div className="flex flex-col gap-4">
        <StaggerItem>
          <h3 className="text-sm font-bold uppercase tracking-wider text-secondary">AI Insights</h3>
        </StaggerItem>
        
        <StaggerItem>
          <div className="border border-contrast/5 rounded-[14px] p-4 bg-surface flex gap-4 items-start">
            <div className="w-10 h-10 rounded-full bg-accent/10 flex items-center justify-center text-accent shrink-0">
              <TrendingUp size={20} />
            </div>
            <div>
              <h4 className="font-bold text-sm mb-1">Forehand Topspin Improved</h4>
              <p className="text-xs text-secondary leading-relaxed">Your average RPM increased by 12% compared to last month. Keep focusing on the low-to-high racket path.</p>
            </div>
          </div>
        </StaggerItem>

        <StaggerItem>
          <div className="border border-contrast/5 rounded-[14px] p-4 bg-surface flex gap-4 items-start">
            <div className="w-10 h-10 rounded-full bg-accent/20 flex items-center justify-center text-accent shrink-0">
              <Zap size={20} />
            </div>
            <div>
              <h4 className="font-bold text-sm mb-1">Serve Toss Inconsistency</h4>
              <p className="text-xs text-secondary leading-relaxed">Detected varying toss heights in your last session. Try the &quot;wall toss&quot; drill to build muscle memory.</p>
            </div>
          </div>
        </StaggerItem>
      </div>

      {/* Recent Sessions */}
      <div className="flex flex-col gap-4">
        <StaggerItem>
          <div className="flex justify-between items-center">
            <h3 className="text-sm font-bold uppercase tracking-wider text-secondary">Recent Sessions</h3>
            <button className="text-xs font-bold text-accent hover:underline">View All</button>
          </div>
        </StaggerItem>

        <StaggerItem>
          <SessionCard 
            date="Today"
            type="Training"
            duration="1h 30m"
            score={85}
            image="https://picsum.photos/seed/session1/200/200"
          />
        </StaggerItem>
        <StaggerItem>
          <SessionCard 
            id="posture"
            date="Today"
            type="Posture Analysis"
            duration="45m"
            score={92}
            image="https://picsum.photos/seed/posture/200/200"
          />
        </StaggerItem>
        <StaggerItem>
          <SessionCard 
            date="Yesterday"
            type="Match"
            duration="2h 15m"
            score={78}
            image="https://picsum.photos/seed/session2/200/200"
          />
        </StaggerItem>
      </div>
    </PageTransition>
  );
}

function SessionCard({ id, date, type, duration, score, image }: SessionCardData) {
  return (
    <Link href={`/data/report/${id || date.toLowerCase()}`} className="block">
      <div className="border border-contrast/5 rounded-[14px] p-3 bg-surface flex items-center gap-4 hover:bg-contrast/5 transition-colors cursor-pointer group">
        <div className="w-16 h-16 rounded-[10px] overflow-hidden relative shrink-0">
          <Image src={image} alt="Session thumbnail" fill className="object-cover" />
          <div className="absolute inset-0 bg-black/20 flex items-center justify-center">
            <Activity size={16} className="text-contrast" />
          </div>
        </div>
        
        <div className="flex-1">
          <div className="flex justify-between items-start mb-1">
            <h4 className="font-bold text-sm">{type}</h4>
            <span className="text-[10px] font-mono font-bold text-secondary">{date}</span>
          </div>
          <div className="flex items-center gap-3 text-xs font-mono">
            <span className="text-contrast">{duration}</span>
            <span className="text-accent font-bold">Score: {score}</span>
          </div>
        </div>

        <div className="w-8 h-8 rounded-full flex items-center justify-center text-secondary group-hover:text-contrast transition-colors">
          <ChevronRight size={20} />
        </div>
      </div>
    </Link>
  );
}
