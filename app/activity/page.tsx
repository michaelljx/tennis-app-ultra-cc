'use client';

import { useState, useMemo, useEffect, Suspense } from 'react';
import Image from 'next/image';
import Link from 'next/link';
import { useSearchParams, useRouter } from 'next/navigation';
import { MapPin, Clock, Users, ChevronRight, ChevronDown, Filter, X, CheckCircle2, Timer, Share2, Plus, Search, Bell } from 'lucide-react';
import { PageTransition, StaggerItem } from '@/components/PageTransition';

function ActivityContent() {
  const searchParams = useSearchParams();
  const router = useRouter();
  
  const [activeType, setActiveType] = useState('ALL');
  const [sortBy, setSortBy] = useState('FOR_YOU');
  const [isDropdownOpen, setIsDropdownOpen] = useState(false);
  const [isMyEventsModalOpen, setIsMyEventsModalOpen] = useState(false);
  const [modalType, setModalType] = useState<'search' | 'messages' | null>(null);
  const [mapModalData, setMapModalData] = useState<{ type: 'explore' } | { type: 'route', event: any } | null>(null);

  const [myInitiatedEvents, setMyInitiatedEvents] = useState([
    { id: 101, title: "Sunday Morning Rally", status: "Active", time: "Sun, 9:00 AM", participants: "3/4" },
    { id: 102, title: "Advanced Drill Session", status: "Completed", time: "Last Wed", participants: "2/2" }
  ]);

  useEffect(() => {
    if (searchParams.get('showMyEvents') === 'true') {
      // eslint-disable-next-line react-hooks/set-state-in-effect
      setIsMyEventsModalOpen(true);
      
      const newTitle = searchParams.get('newTitle');
      const newTime = searchParams.get('newTime');
      const newSpots = searchParams.get('newSpots');
      
      if (newTitle) {
        setMyInitiatedEvents(prev => [
          {
            id: Date.now(),
            title: newTitle,
            status: "Active",
            time: newTime || "Just now",
            participants: `1/${newSpots || '2'}`
          },
          ...prev
        ]);
        
        // Clean up URL so it doesn't keep adding on refresh
        router.replace('/activity');
      }
    }
  }, [searchParams, router]);

  const allEvents = useMemo(() => [
    {
      id: 1,
      title: "Weekend Mixed Doubles",
      location: "Chaoyang Tennis Center",
      time: "Sat, 3:00 PM",
      level: "NTRP 3.0-4.0",
      spots: "2/4",
      organizer: { name: "David W.", avatar: "https://picsum.photos/seed/david/100/100" },
      matchScore: 95,
      type: 'DOUBLES',
      distance: 2.5, // km
      timestamp: new Date().getTime() + 86400000 // Tomorrow
    },
    {
      id: 2,
      title: "Morning Drill Session",
      location: "Olympic Forest Park",
      time: "Sun, 8:00 AM",
      level: "NTRP 4.0+",
      spots: "1/2",
      organizer: { name: "Coach Li", avatar: "https://picsum.photos/seed/li/100/100" },
      matchScore: 88,
      type: 'SINGLE',
      distance: 5.2, // km
      timestamp: new Date().getTime() + 172800000 // In 2 days
    },
    {
      id: 3,
      title: "Advanced Singles Match",
      location: "Workers Stadium",
      time: "Today, 6:00 PM",
      level: "NTRP 4.5+",
      spots: "0/2",
      organizer: { name: "Sarah J.", avatar: "https://picsum.photos/seed/sarah/100/100" },
      matchScore: 92,
      type: 'SINGLE',
      distance: 1.2, // km
      timestamp: new Date().getTime() + 3600000 // In 1 hour
    }
  ], []);

  const filteredAndSortedEvents = useMemo(() => {
    let result = [...allEvents];

    // Filter by type
    if (activeType !== 'ALL') {
      result = result.filter(event => event.type === activeType);
    }

    // Sort
    if (sortBy === 'FOR_YOU') {
      result.sort((a, b) => b.matchScore - a.matchScore);
    } else if (sortBy === 'NEARBY') {
      result.sort((a, b) => a.distance - b.distance);
    } else if (sortBy === 'THIS_WEEK') {
      result.sort((a, b) => a.timestamp - b.timestamp);
    }

    return result;
  }, [allEvents, activeType, sortBy]);

  const sortOptions = [
    { id: 'FOR_YOU', label: 'For You' },
    { id: 'NEARBY', label: 'Nearby' },
    { id: 'THIS_WEEK', label: 'This Week' }
  ];

  const typeOptions = ['ALL', 'SINGLE', 'DOUBLES'];

  const myJoinedEvents = [
    { id: 201, title: "Weekend Mixed Doubles", status: "Confirmed", time: "Sat, 3:00 PM", organizer: "David W." },
    { id: 202, title: "Evening Singles Match", status: "Pending", time: "Mon, 7:00 PM", organizer: "Mike R." }
  ];

  return (
    <PageTransition className="flex flex-col pb-24">
      {/* Sticky Top Section */}
      <div className="sticky top-0 z-40 bg-base/95 backdrop-blur-md px-4 pt-4 pb-2 flex flex-col gap-6 border-b border-contrast/5">
        {/* Header */}
        <StaggerItem>
          <header className="flex justify-between items-center py-2">
            <button 
              onClick={() => setIsMyEventsModalOpen(true)}
              className="text-2xl font-bold uppercase tracking-tight hover:text-accent transition-colors flex items-center gap-2 group"
            >
              MY Events
              <ChevronRight size={20} className="text-secondary group-hover:text-accent group-hover:translate-x-1 transition-all" />
            </button>
            <div className="flex items-center gap-2">
              <button onClick={() => setModalType('search')} className="w-10 h-10 rounded-[10px] bg-surface flex items-center justify-center hover:bg-contrast/10 transition-colors">
                <Search size={20} />
              </button>
              <button onClick={() => setModalType('messages')} className="relative w-10 h-10 rounded-[10px] bg-surface flex items-center justify-center hover:bg-contrast/10 transition-colors">
                <Bell size={20} />
                <span className="absolute top-2.5 right-2.5 w-2 h-2 bg-red-500 rounded-full border border-base"></span>
              </button>
              <Link href="/activity/create">
                <button className="w-10 h-10 bg-surface text-accent flex items-center justify-center rounded-[10px] hover:bg-accent hover:text-base transition-colors">
                  <Plus size={20} />
                </button>
              </Link>
            </div>
          </header>
        </StaggerItem>

        {/* Map / Discovery Area */}
        <StaggerItem>
          <button 
            onClick={() => setMapModalData({ type: 'explore' })}
            className="w-full bg-surface rounded-[14px] h-16 relative overflow-hidden flex items-center justify-between px-4 border border-contrast/5 group shadow-sm hover:shadow-md transition-all"
          >
            <div className="absolute inset-0 bg-[url('https://picsum.photos/seed/map/800/200')] bg-cover bg-center opacity-40 grayscale group-hover:opacity-60 transition-opacity" />
            <div className="relative z-10 flex items-center gap-3">
              <div className="w-8 h-8 rounded-full bg-accent/10 flex items-center justify-center text-accent">
                <MapPin size={16} />
              </div>
              <span className="font-bold text-sm tracking-wide">Explore Nearby Courts</span>
            </div>
            <ChevronRight size={20} className="relative z-10 text-secondary group-hover:text-accent transition-colors" />
          </button>
        </StaggerItem>

        {/* Filters & Sorting */}
        <StaggerItem>
          <div className="flex items-center gap-2 overflow-x-auto pb-2 scrollbar-hide relative">
            {/* Dropdown Filter */}
            <div className="relative shrink-0">
              <button 
                onClick={() => setIsDropdownOpen(!isDropdownOpen)}
                className={`flex items-center gap-2 px-4 py-2 rounded-[10px] text-[10px] tracking-[0.15em] font-bold uppercase border transition-colors ${
                  activeType !== 'ALL' ? 'bg-surface text-accent border-surface' : 'bg-surface text-accent border-contrast/5'
                }`}
              >
                <Filter size={14} />
                <span>{activeType}</span>
                <ChevronDown size={14} className={`transition-transform ${isDropdownOpen ? 'rotate-180' : ''}`} />
              </button>

              {isDropdownOpen && (
                <>
                  <div 
                    className="fixed inset-0 z-40" 
                    onClick={() => setIsDropdownOpen(false)}
                  />
                  <div className="absolute top-full left-0 mt-2 w-40 bg-surface border border-contrast/5 rounded-[12px] shadow-xl z-50 overflow-hidden">
                    {typeOptions.map((type) => (
                      <button
                        key={type}
                        onClick={() => {
                          setActiveType(type);
                          setIsDropdownOpen(false);
                        }}
                        className={`w-full text-left px-4 py-3 text-[10px] tracking-[0.15em] font-bold uppercase transition-colors hover:bg-contrast/5 ${
                          activeType === type ? 'text-accent' : 'text-secondary'
                        }`}
                      >
                        {type}
                      </button>
                    ))}
                  </div>
                </>
              )}
            </div>

            {/* Vertical Divider */}
            <div className="w-[1px] h-6 bg-contrast/5 shrink-0 mx-1" />

            {/* Sorting Buttons */}
            {sortOptions.map((option) => (
              <button 
                key={option.id}
                onClick={() => setSortBy(option.id)}
                className={`whitespace-nowrap px-4 py-2 rounded-[10px] text-[10px] tracking-[0.15em] font-bold uppercase border transition-colors ${
                  sortBy === option.id 
                    ? 'bg-surface text-accent border-surface' 
                    : 'bg-surface text-secondary border-contrast/5 hover:border-contrast/20'
                }`}
              >
                {option.label}
              </button>
            ))}
          </div>
        </StaggerItem>
      </div>

      {/* Event List */}
      <div className="flex flex-col gap-4 px-4 pt-4">
        {filteredAndSortedEvents.length > 0 ? (
          filteredAndSortedEvents.map(event => (
            <StaggerItem key={event.id}>
              <EventCard 
                {...event}
                onClick={() => setMapModalData({ type: 'route', event })}
              />
            </StaggerItem>
          ))
        ) : (
          <StaggerItem>
            <div className="py-12 text-center">
              <p className="text-secondary text-sm">No events found for this filter.</p>
            </div>
          </StaggerItem>
        )}
      </div>

      {/* MY Events Modal */}
      {isMyEventsModalOpen && (
        <div className="fixed inset-0 z-[100] flex items-end sm:items-center justify-center p-0 sm:p-4">
          <div 
            className="absolute inset-0 bg-black/80 backdrop-blur-sm"
            onClick={() => setIsMyEventsModalOpen(false)}
          />
          <div className="relative w-full max-w-lg bg-surface rounded-t-[24px] sm:rounded-[24px] max-h-[90vh] overflow-hidden flex flex-col animate-in slide-in-from-bottom duration-300">
            <div className="flex justify-between items-center p-6 border-b border-contrast/5">
              <h2 className="text-xl font-bold uppercase tracking-tight">My Events</h2>
              <button 
                onClick={() => setIsMyEventsModalOpen(false)}
                className="w-10 h-10 rounded-full bg-contrast/5 flex items-center justify-center hover:bg-contrast/10 transition-colors"
              >
                <X size={20} />
              </button>
            </div>

            <div className="flex-1 overflow-y-auto p-6 space-y-8">
              {/* Initiated Section */}
              <section>
                <h3 className="text-[10px] font-bold uppercase tracking-[0.15em] text-secondary mb-4 flex items-center gap-2">
                  <div className="w-1.5 h-1.5 rounded-full bg-accent" />
                  Events I Initiated
                </h3>
                <div className="space-y-3">
                  {myInitiatedEvents.map(event => (
                    <MyEventItem key={event.id} event={event} type="initiated" />
                  ))}
                </div>
              </section>

              {/* Joined Section */}
              <section>
                <h3 className="text-[10px] font-bold uppercase tracking-[0.15em] text-secondary mb-4 flex items-center gap-2">
                  <div className="w-1.5 h-1.5 rounded-full bg-premium" />
                  Events I Joined
                </h3>
                <div className="space-y-3">
                  {myJoinedEvents.map(event => (
                    <MyEventItem key={event.id} event={event} type="joined" />
                  ))}
                </div>
              </section>
            </div>
          </div>
        </div>
      )}

      {/* Search & Messages Modal */}
      {modalType && (
        <div 
          className="fixed inset-0 z-[100] flex items-end sm:items-center justify-center bg-black/80 backdrop-blur-sm transition-opacity" 
          onClick={() => setModalType(null)}
        >
          <div 
            className="w-full sm:w-[400px] h-[70vh] sm:h-[600px] bg-surface rounded-t-[24px] sm:rounded-[24px] flex flex-col overflow-hidden animate-in slide-in-from-bottom-full sm:slide-in-from-bottom-0 sm:zoom-in-95 duration-200"
            onClick={e => e.stopPropagation()}
          >
            <div className="flex items-center justify-between p-4 border-b border-contrast/5 bg-surface sticky top-0 z-10">
              <h3 className="text-lg font-bold">
                {modalType === 'search' && '搜索 (Search)'}
                {modalType === 'messages' && '消息 (Messages)'}
              </h3>
              <button onClick={() => setModalType(null)} className="p-2 bg-contrast/5 rounded-full hover:bg-contrast/10 transition-colors">
                <X size={20} />
              </button>
            </div>
            <div className="flex-1 overflow-y-auto p-4 flex flex-col gap-4">
              {modalType === 'search' && (
                <div className="flex flex-col gap-4">
                  <div className="relative">
                    <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-contrast/40" size={18} />
                    <input type="text" placeholder="搜索活动或球友..." className="w-full bg-contrast/5 rounded-full py-2.5 pl-10 pr-4 text-sm outline-none focus:ring-2 focus:ring-accent/20 transition-all text-contrast placeholder:text-secondary" />
                  </div>
                  <div className="flex gap-2 border-b border-contrast/5 pb-2">
                    <button className="px-4 py-1.5 text-xs font-bold bg-accent text-base rounded-full">活动 (Events)</button>
                    <button className="px-4 py-1.5 text-xs font-bold text-secondary hover:bg-contrast/10 rounded-full transition-colors">球友 (Players)</button>
                  </div>
                  <div className="text-center text-sm text-secondary py-8">
                    输入关键字开始搜索
                  </div>
                </div>
              )}
              {modalType === 'messages' && (
                <div className="flex flex-col gap-4">
                  <div className="flex gap-2 border-b border-contrast/5 pb-2 overflow-x-auto scrollbar-hide">
                    <button className="px-4 py-1.5 text-xs font-bold bg-accent text-base rounded-full whitespace-nowrap">系统消息</button>
                    <button className="px-4 py-1.5 text-xs font-bold text-secondary hover:bg-contrast/10 rounded-full transition-colors whitespace-nowrap">活动消息</button>
                    <button className="px-4 py-1.5 text-xs font-bold text-secondary hover:bg-contrast/10 rounded-full transition-colors whitespace-nowrap">个人私信</button>
                  </div>
                  <div className="flex flex-col gap-3">
                    {[1, 2, 3].map(i => (
                      <div key={i} className="flex gap-3 p-3 rounded-2xl bg-contrast/5">
                        <div className="w-10 h-10 rounded-full bg-accent/10 flex items-center justify-center flex-shrink-0 text-accent">
                          <Bell size={18} />
                        </div>
                        <div className="flex flex-col gap-1">
                          <div className="flex items-center justify-between">
                            <span className="font-bold text-sm">系统通知</span>
                            <span className="text-[10px] uppercase tracking-[0.15em] font-bold text-secondary">2小时前</span>
                          </div>
                          <p className="text-xs text-secondary line-clamp-2">
                            您的会员订阅即将在 3 天后到期，请及时续费以继续享受 Pro 特权。
                          </p>
                        </div>
                      </div>
                    ))}
                  </div>
                </div>
              )}
            </div>
          </div>
        </div>
      )}
      {/* Map Modal */}
      {mapModalData && (
        <div className="fixed inset-0 z-[100] flex flex-col bg-base animate-in fade-in duration-200">
          <div className="flex items-center justify-between p-4 bg-surface border-b border-contrast/5 shrink-0">
            <h2 className="text-lg font-bold">
              {mapModalData.type === 'explore' ? 'Nearby Courts' : 'Route to Event'}
            </h2>
            <button 
              onClick={() => setMapModalData(null)}
              className="w-10 h-10 rounded-full bg-contrast/5 flex items-center justify-center hover:bg-contrast/10 transition-colors"
            >
              <X size={20} />
            </button>
          </div>
          
          <div className="flex-1 relative bg-contrast/5 overflow-hidden">
            {/* Fake Map Background */}
            <div className="absolute inset-0 bg-[url('https://picsum.photos/seed/map-large/800/1200')] bg-cover bg-center opacity-50 grayscale" />
            
            {/* Map Content Overlays */}
            {mapModalData.type === 'explore' ? (
              // Show nearby courts pins
              <>
                <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 flex flex-col items-center">
                  <div className="w-4 h-4 bg-blue-500 rounded-full border-2 border-white shadow-lg animate-pulse" />
                  <span className="mt-1 text-[10px] font-bold bg-surface px-2 py-0.5 rounded-full shadow-sm">You</span>
                </div>
                
                {/* Court 1 */}
                <div className="absolute top-[30%] left-[40%] flex flex-col items-center cursor-pointer hover:scale-110 transition-transform">
                  <div className="w-8 h-8 bg-accent rounded-full flex items-center justify-center text-base shadow-lg">
                    <MapPin size={16} />
                  </div>
                  <span className="mt-1 text-[10px] font-bold bg-surface px-2 py-0.5 rounded-full shadow-sm">Chaoyang Center</span>
                </div>
                
                {/* Court 2 */}
                <div className="absolute top-[60%] left-[70%] flex flex-col items-center cursor-pointer hover:scale-110 transition-transform">
                  <div className="w-8 h-8 bg-accent rounded-full flex items-center justify-center text-base shadow-lg">
                    <MapPin size={16} />
                  </div>
                  <span className="mt-1 text-[10px] font-bold bg-surface px-2 py-0.5 rounded-full shadow-sm">Olympic Park</span>
                </div>
              </>
            ) : (
              // Show route to event
              <>
                {/* Route Line (Fake using SVG) */}
                <svg className="absolute inset-0 w-full h-full pointer-events-none" style={{ zIndex: 1 }}>
                  <path 
                    d="M 50% 50% Q 60% 40% 70% 30%" 
                    fill="none" 
                    stroke="var(--color-accent)" 
                    strokeWidth="4" 
                    strokeDasharray="8 8"
                  />
                </svg>

                {/* User Location */}
                <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 flex flex-col items-center z-10">
                  <div className="w-4 h-4 bg-blue-500 rounded-full border-2 border-white shadow-lg" />
                  <span className="mt-1 text-[10px] font-bold bg-surface px-2 py-0.5 rounded-full shadow-sm">You</span>
                </div>

                {/* Event Location */}
                <div className="absolute top-[30%] left-[70%] -translate-x-1/2 -translate-y-1/2 flex flex-col items-center z-10">
                  <div className="w-10 h-10 bg-accent rounded-full flex items-center justify-center text-base shadow-lg animate-bounce">
                    <MapPin size={20} />
                  </div>
                  <span className="mt-1 text-[10px] font-bold bg-surface px-2 py-0.5 rounded-full shadow-sm whitespace-nowrap">
                    {mapModalData.event.location}
                  </span>
                </div>

                {/* Event Info Card at bottom */}
                <div className="absolute bottom-6 left-4 right-4 bg-surface rounded-2xl p-4 shadow-2xl border border-contrast/5 z-20">
                  <h3 className="font-bold text-lg mb-1">{mapModalData.event.title}</h3>
                  <div className="flex items-center gap-2 text-sm text-secondary mb-4">
                    <Clock size={14} />
                    <span>{mapModalData.event.time}</span>
                    <span>•</span>
                    <span>{mapModalData.event.distance}km away</span>
                  </div>
                  <button className="w-full bg-accent text-base font-bold py-3 rounded-xl hover:bg-accent/90 transition-colors">
                    Navigate
                  </button>
                </div>
              </>
            )}
          </div>
        </div>
      )}
    </PageTransition>
  );
}

export default function ActivityPage() {
  return (
    <Suspense fallback={<div className="p-4 text-center">Loading...</div>}>
      <ActivityContent />
    </Suspense>
  );
}

function MyEventItem({ event, type }: { event: any, type: 'initiated' | 'joined' }) {
  const isCompleted = event.status === 'Completed';
  const isPending = event.status === 'Pending';

  const handleShare = (e: React.MouseEvent) => {
    e.stopPropagation();
    if (navigator.share) {
      navigator.share({
        title: event.title,
        text: `Join my tennis event: ${event.title} at ${event.time}`,
        url: window.location.href,
      }).catch(console.error);
    } else {
      // Fallback for browsers that don't support Web Share API
      alert(`Share link copied for: ${event.title}`);
    }
  };

  return (
    <div className="p-4 border border-contrast/5 rounded-[16px] bg-contrast/5 hover:bg-contrast/10 transition-colors cursor-pointer group">
      <div className="flex justify-between items-start mb-2">
        <h4 className="font-bold text-sm group-hover:text-accent transition-colors">{event.title}</h4>
        <div className="flex items-center gap-2">
          {type === 'initiated' && (
            <button 
              onClick={handleShare}
              className="p-1.5 text-secondary hover:text-accent hover:bg-accent/10 rounded-full transition-colors"
              title="Share Event"
            >
              <Share2 size={14} />
            </button>
          )}
          <span className={`text-[10px] font-bold uppercase px-2 py-1 rounded-full ${
            isCompleted ? 'bg-contrast/10 text-secondary' : 
            isPending ? 'bg-accent/20 text-accent' : 
            'bg-accent/10 text-accent'
          }`}>
            {event.status}
          </span>
        </div>
      </div>
      <div className="flex items-center gap-4 text-[11px] font-mono text-secondary">
        <div className="flex items-center gap-1">
          <Clock size={12} />
          <span>{event.time}</span>
        </div>
        {type === 'initiated' ? (
          <div className="flex items-center gap-1">
            <Users size={12} />
            <span>{event.participants} Participants</span>
          </div>
        ) : (
          <div className="flex items-center gap-1">
            <Users size={12} />
            <span>by {event.organizer}</span>
          </div>
        )}
      </div>
    </div>
  );
}

function EventCard({ title, location, time, level, spots, organizer, matchScore, distance, onClick }: any) {
  return (
    <div onClick={onClick} className="border border-contrast/10 rounded-[14px] p-4 bg-surface hover:-translate-y-[2px] transition-transform duration-200 cursor-pointer group">
      <div className="flex justify-between items-start mb-3">
        <div>
          <h3 className="font-bold text-lg leading-tight mb-1">{title}</h3>
          <div className="flex items-center gap-1 text-secondary text-xs">
            <MapPin size={12} />
            <span>{location} • {distance}km away</span>
          </div>
        </div>
        <div className="flex flex-col items-end">
          <span className="text-[10px] font-bold uppercase text-accent bg-accent/10 px-2 py-1 rounded-sm mb-1">
            {matchScore}% Match
          </span>
          <span className="text-[10px] font-mono font-bold text-secondary">{level}</span>
        </div>
      </div>

      <div className="flex items-center gap-4 text-sm font-mono mb-4">
        <div className="flex items-center gap-1.5 text-contrast">
          <Clock size={16} className="text-accent" />
          <span>{time}</span>
        </div>
        <div className="flex items-center gap-1.5 text-contrast">
          <Users size={16} className="text-accent" />
          <span>{spots} Spots</span>
        </div>
      </div>

      <div className="flex items-center justify-between pt-3 border-t border-contrast/5">
        <div className="flex items-center gap-2">
          <Image src={organizer.avatar} alt={organizer.name} width={24} height={24} className="rounded-full" />
          <span className="text-xs text-secondary">by <span className="font-bold text-contrast">{organizer.name}</span></span>
        </div>
        <button 
          onClick={(e) => e.stopPropagation()}
          className="bg-accent text-base text-xs font-bold uppercase px-4 py-2 rounded-[10px] hover:bg-accent/80 transition-colors"
        >
          Join
        </button>
      </div>
    </div>
  );
}
