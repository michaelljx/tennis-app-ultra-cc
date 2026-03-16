'use client';

import { ArrowLeft, Play, Clock, Activity, Flame, Video, Heart, MessageCircle, Footprints } from 'lucide-react';
import Link from 'next/link';
import Image from 'next/image';
import { PageTransition, StaggerItem } from '@/components/PageTransition';

// Mock data for media feed
const mediaFeed = [
  {
    id: 's1',
    date: '15 Mar 2026 at 14:29',
    duration: '0:34',
    type: 'Rally',
    player1: {
      name: 'Fanqi Yu',
      initials: 'FY',
      isPro: true,
      distance: '2.03 km',
      calories: '459 kcal',
      shots: 183
    },
    clips: [
      {
        id: 'main',
        title: 'Full Session',
        subtitle: 'HD · 60 fps',
        count: 'Swing Stick',
        thumbnail: 'https://picsum.photos/seed/tennis1/800/450',
        isMain: true,
        likes: 0,
        comments: 0
      },
      { id: 'h1', title: 'AI Highlights', subtitle: 'RALLY BY RALLY', count: '10 RALLIES', thumbnail: 'https://picsum.photos/seed/tennis2/400/225', icon: '🧠' },
      { id: 'h2', title: '5 Most Tiring Rallies', subtitle: 'RALLY BY RALLY', count: '5 RALLIES', thumbnail: 'https://picsum.photos/seed/tennis3/400/225' },
      { id: 'h3', title: '5 Longest Rallies', subtitle: 'RALLY BY RALLY', count: '5 RALLIES', thumbnail: 'https://picsum.photos/seed/tennis4/400/225' },
    ]
  }
];

export default function MediaCenterPage() {
  return (
    <PageTransition className="flex flex-col min-h-screen pb-24">
      {/* Header */}
      <header className="sticky top-0 z-50 bg-base/80 backdrop-blur-md border-b border-contrast/5 px-4 py-4 flex items-center gap-4">
        <Link href="/profile" className="w-10 h-10 rounded-full bg-surface border border-contrast/5 flex items-center justify-center hover:bg-contrast/5 transition-colors">
          <ArrowLeft size={20} />
        </Link>
        <h1 className="text-xl font-bold uppercase tracking-tight">Media Center</h1>
      </header>

      <div className="p-4 flex flex-col gap-6">
        {mediaFeed.map((session, index) => (
          <StaggerItem key={session.id}>
            <div className="flex flex-col gap-4">
              {/* Main Session Card */}
              <div className="bg-surface border border-contrast/5 rounded-[20px] p-5 shadow-sm">
                {/* Header Info */}
                <div className="flex items-center gap-2 text-secondary text-[10px] uppercase tracking-[0.15em] font-bold mb-1">
                  <span>{session.date}</span>
                  <span className="text-contrast/20">|</span>
                  <Clock size={14} />
                  <span>{session.duration}</span>
                </div>
                <div className="flex items-center gap-1.5 text-secondary text-[10px] uppercase tracking-[0.15em] font-bold mb-6">
                  <Activity size={14} />
                  <span>{session.type}</span>
                </div>

                {/* Player 1 */}
                <div className="flex items-center justify-between mb-6">
                  <div className="flex items-center gap-4">
                    <div className="relative">
                      <div className="w-14 h-14 rounded-full bg-contrast/5 flex items-center justify-center text-xl font-bold text-accent">
                        {session.player1.initials}
                      </div>
                      {session.player1.isPro && (
                        <div className="absolute -bottom-1 left-1/2 -translate-x-1/2 bg-accent text-base text-[10px] font-bold px-1.5 py-0.5 rounded-full border-2 border-surface">
                          PRO
                        </div>
                      )}
                    </div>
                    <div>
                      <h3 className="text-lg font-bold mb-1">{session.player1.name}</h3>
                      <div className="flex items-center gap-3 text-sm text-secondary">
                        <div className="flex items-center gap-1">
                          <Footprints size={14} className="text-accent" />
                          <span>{session.player1.distance}</span>
                        </div>
                        <span className="text-contrast/20">|</span>
                        <div className="flex items-center gap-1">
                          <Flame size={14} className="text-accent" />
                          <span>{session.player1.calories}</span>
                        </div>
                      </div>
                    </div>
                  </div>
                  <div className="text-right">
                    <div className="text-3xl font-display font-bold leading-none">{session.player1.shots}</div>
                    <div className="text-[10px] uppercase tracking-[0.15em] font-bold text-secondary mt-1">shots hit</div>
                  </div>
                </div>

                {/* Horizontal Video List */}
                <div className="flex overflow-x-auto pb-4 -mx-5 px-5 gap-4 scrollbar-hide mt-6">
                  {session.clips.map((clip) => (
                    <div key={clip.id} className="flex-none w-[280px] group cursor-pointer">
                      <div className="relative aspect-video rounded-[16px] overflow-hidden bg-surface mb-3">
                        <Image src={clip.thumbnail} alt={clip.title} fill className="object-cover" />
                        
                        {clip.isMain && (
                          <div className="absolute top-2 left-2 bg-black/80 backdrop-blur-md rounded-lg px-2 py-1 flex flex-col gap-0.5">
                            <span className="text-[10px] font-bold">{clip.subtitle}</span>
                            <div className="flex items-center gap-1 text-[10px]">
                              <Video size={10} />
                              <span>{clip.count}</span>
                            </div>
                          </div>
                        )}

                        <div className="absolute inset-0 flex items-center justify-center bg-black/30 group-hover:bg-black/50 transition-colors">
                          <div className="w-14 h-14 rounded-full bg-black/40 backdrop-blur-sm flex items-center justify-center text-accent shadow-lg transform scale-90 group-hover:scale-100 transition-transform">
                            <Play size={28} className="ml-1 fill-accent" />
                          </div>
                        </div>
                      </div>
                      
                      <div className="flex flex-col gap-1">
                        <h4 className="font-bold text-base flex items-center gap-1.5">
                          {clip.icon && <span>{clip.icon}</span>}
                          {clip.title}
                        </h4>
                        {!clip.isMain && (
                          <>
                            <span className="text-[10px] font-bold text-secondary uppercase tracking-[0.15em]">{clip.subtitle}</span>
                            <span className="text-[10px] font-bold text-secondary uppercase tracking-[0.15em]">{clip.count}</span>
                          </>
                        )}
                        {clip.isMain && (
                          <div className="flex items-center gap-4 text-secondary mt-1">
                            <div className="flex items-center gap-1.5 hover:text-accent transition-colors">
                              <Heart size={16} />
                              <span className="text-xs">{clip.likes}</span>
                            </div>
                            <div className="flex items-center gap-1.5 hover:text-accent transition-colors">
                              <MessageCircle size={16} />
                              <span className="text-xs">{clip.comments}</span>
                            </div>
                          </div>
                        )}
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          </StaggerItem>
        ))}
      </div>
    </PageTransition>
  );
}
