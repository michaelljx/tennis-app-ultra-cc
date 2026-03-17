'use client';

import { useState, useEffect } from 'react';
import Image from 'next/image';
import Link from 'next/link';
import { Heart, MessageCircle, Share2, Play, Plus, UserPlus, Users, MessageSquare } from 'lucide-react';

import { PageTransition, StaggerItem } from '@/components/PageTransition';
import type { FeedPost } from '@/types';

export default function Home() {
  const [mounted, setMounted] = useState(false);
  const [activeTab, setActiveTab] = useState<'following' | 'foryou'>('following');

  useEffect(() => {
    // eslint-disable-next-line react-hooks/set-state-in-effect
    setMounted(true);
  }, []);

  const greeting = (() => {
    if (!mounted) return 'Welcome back';
    const hour = new Date().getHours();
    if (hour >= 5 && hour < 12) return 'Good Morning';
    if (hour >= 12 && hour < 18) return 'Good Afternoon';
    return 'Good Evening';
  })();

  const followingFeed = [
    {
      user: { name: "Alex Chen", level: "4.5", avatar: "https://picsum.photos/seed/alex/100/100" },
      content: "Great session today! Working on my backhand slice. The AI coach suggested keeping the racket face slightly more open on contact.",
      image: "https://picsum.photos/seed/tennis1/600/400",
      likes: 124,
      comments: 12,
      time: "2h ago"
    },
    {
      user: { name: "Sarah Lin", level: "3.0", avatar: "https://picsum.photos/seed/sarah/100/100" },
      content: "First time trying the new drills. Legs are burning but it feels good! 🔥",
      image: "https://picsum.photos/seed/tennis2/600/400",
      likes: 89,
      comments: 5,
      time: "5h ago"
    }
  ];

  const forYouFeed = [
    {
      user: { name: "Mike Johnson", level: "5.0", avatar: "https://picsum.photos/seed/mike/100/100" },
      content: "Check out this serve analysis. AI detected a slight hitch in the trophy position. Fixed it and gained 5mph!",
      image: "https://picsum.photos/seed/tennis3/600/400",
      likes: 256,
      comments: 18,
      time: "1h ago"
    },
    {
      user: { name: "Elena Rodriguez", level: "4.0", avatar: "https://picsum.photos/seed/elena/100/100" },
      content: "Match day! AI predicted a 65% win probability based on my recent form. Let's see if it's right. 🎾",
      image: "https://picsum.photos/seed/tennis4/600/400",
      likes: 142,
      comments: 24,
      time: "3h ago"
    }
  ];

  const currentFeed = activeTab === 'following' ? followingFeed : forYouFeed;

  return (
    <div className="flex flex-col gap-6">
      {/* Header - Fixed at top */}
      <header className="sticky top-0 z-50 flex justify-between items-center px-4 py-4 bg-base/80 backdrop-blur-md border-b border-contrast/5">
        <button 
          onClick={() => window.dispatchEvent(new CustomEvent('open-ai-companion'))}
          className="w-10 h-10 bg-surface text-premium rounded-full flex items-center justify-center transition-transform hover:scale-105 active:scale-95 shadow-sm"
        >
          <MessageSquare size={20} />
        </button>
        <div className="flex gap-4 text-[10px] tracking-[0.15em] font-bold text-secondary uppercase">
          <button 
            onClick={() => setActiveTab('following')}
            className={`pb-1 transition-all ${activeTab === 'following' ? 'text-contrast border-b-2 border-contrast' : 'text-secondary hover:text-contrast'}`}
          >
            Following
          </button>
          <button 
            onClick={() => setActiveTab('foryou')}
            className={`pb-1 transition-all ${activeTab === 'foryou' ? 'text-contrast border-b-2 border-contrast' : 'text-secondary hover:text-contrast'}`}
          >
            For You
          </button>
        </div>
      </header>

      <PageTransition className="flex flex-col gap-6 px-4 pb-4">
        {/* Hero / Highlight Card */}
        <StaggerItem>
          <div className="bg-surface rounded-[14px] p-6 text-contrast relative overflow-hidden group cursor-pointer">
          <div className="absolute inset-0 opacity-20 bg-[url('https://picsum.photos/seed/tennis-court/800/600')] bg-cover bg-center mix-blend-overlay" />
          <div className="relative z-10">
            <div className="flex items-center gap-2 mb-4">
              <span className="bg-premium text-base text-[10px] tracking-[0.15em] font-bold px-2 py-1 uppercase rounded-sm">AI Highlight</span>
            </div>
            {/* Dynamic greeting based on time of day */}
            <h2 className="font-display text-3xl font-bold leading-tight mb-2">{greeting}, Michael</h2>
            
            {/* TODO: Call AI API here to generate dynamic analysis summary and daily quote */}
            {/* Example: const aiSummary = await fetchAISummary(); */}
            <p className="text-sm opacity-90 mb-6 max-w-[80%]">
              Your AI analysis shows a 15% improvement in toss consistency.
            </p>
            
            <Link href="/activity" className="inline-flex items-center gap-3 bg-contrast/10 backdrop-blur-md border border-contrast/20 pl-2 pr-6 py-2 rounded-full group/btn hover:bg-premium hover:border-premium transition-all duration-300 shadow-lg">
              <div className="w-10 h-10 bg-premium rounded-full flex items-center justify-center text-base group-hover/btn:bg-surface group-hover/btn:text-premium transition-colors duration-300">
                <Play fill="currentColor" size={18} className="ml-1" />
              </div>
              <span className="font-bold text-xs uppercase tracking-[0.15em] group-hover/btn:text-base transition-colors duration-300">GO FOR SWING</span>
            </Link>
          </div>
          </div>
        </StaggerItem>

        {/* Feed List */}
        <div className="flex flex-col gap-6">
          {currentFeed.map((post, index) => (
            <StaggerItem key={`${activeTab}-${index}`}>
              <FeedCard 
                user={post.user}
                content={post.content}
                image={post.image}
                likes={post.likes}
                comments={post.comments}
                time={post.time}
              />
            </StaggerItem>
          ))}
        </div>
      </PageTransition>
    </div>
  );
}

function FeedCard({ user, content, image, likes, comments, time }: FeedPost) {
  const [showOptions, setShowOptions] = useState(false);

  return (
    <div className="border border-contrast/5 rounded-[14px] overflow-hidden bg-surface hover:-translate-y-[2px] transition-transform duration-200">
      {/* User Info */}
      <div className="p-4 flex items-center justify-between">
        <div className="flex items-center gap-3">
          <Image src={user.avatar} alt={user.name} width={40} height={40} className="rounded-full bg-contrast/5" />
          <div>
            <h3 className="font-bold text-sm">{user.name}</h3>
            <p className="text-[10px] font-mono text-secondary uppercase">NTRP {user.level} • {time}</p>
          </div>
        </div>
           <div className="relative">
          <button
            onClick={() => setShowOptions(true)}
            className="text-xs font-bold uppercase text-base bg-accent px-4 py-2 rounded-[10px] hover:bg-accent/80 transition-colors flex items-center gap-1"
          >
            <Plus size={14} />
            Add
          </button>

            {showOptions && (
              <div 
                onClick={() => setShowOptions(false)}
                className="fixed inset-0 z-10"
              />
            )}
            {showOptions && (
              <div
                className="absolute right-0 top-0 z-20 flex gap-2 bg-surface p-1 rounded-[11px] shadow-2xl border border-contrast/5"
              >
                <button
                  onClick={() => setShowOptions(false)}
                  className="text-[10px] font-bold uppercase text-contrast bg-contrast/10 px-3 py-2 rounded-[10px] flex items-center gap-1 whitespace-nowrap hover:scale-105 active:scale-95 transition-transform"
                >
                  <UserPlus size={12} />
                  Follow
                </button>
                <button
                  onClick={() => setShowOptions(false)}
                  className="text-[10px] font-bold uppercase text-base bg-accent px-3 py-2 rounded-[10px] flex items-center gap-1 whitespace-nowrap hover:scale-105 active:scale-95 transition-transform"
                >
                  <Users size={12} />
                  Friend
                </button>
              </div>
            )}
        </div>
      </div>

      {/* Content */}
      <div className="px-4 pb-3">
        <p className="text-sm leading-relaxed">{content}</p>
      </div>

      {/* Media */}
      <div className="relative aspect-[4/3] w-full bg-contrast/5">
        <Image src={image} alt="Post media" fill className="object-cover" />
      </div>

      {/* Actions */}
      <div className="p-4 flex items-center gap-6 border-t border-contrast/5">
        <button className="flex items-center gap-2 text-secondary hover:text-accent transition-colors">
          <Heart size={20} />
          <span className="text-xs font-mono font-bold">{likes}</span>
        </button>
        <button className="flex items-center gap-2 text-secondary hover:text-contrast transition-colors">
          <MessageCircle size={20} />
          <span className="text-xs font-mono font-bold">{comments}</span>
        </button>
        <button className="flex items-center gap-2 text-secondary hover:text-contrast transition-colors ml-auto">
          <Share2 size={20} />
        </button>
      </div>
    </div>
  );
}
