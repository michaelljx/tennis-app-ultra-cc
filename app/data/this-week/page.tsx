'use client';

import { useState } from 'react';
import { ArrowLeft, Calendar, PieChart, Activity, Repeat, PlayCircle, TrendingUp, MapPin, X, Share2, Download, Upload, Sparkles } from 'lucide-react';
import Link from 'next/link';
import Image from 'next/image';
import { PageTransition, StaggerItem } from '@/components/PageTransition';
import { ComposedChart, Bar, Line, XAxis, YAxis, Tooltip, ResponsiveContainer, Cell, LineChart, Legend } from 'recharts';

type DataRange = 'week' | 'month' | 'year';

const dataByRange = {
  week: {
    title: 'This Week Details',
    location: 'Central Park Tennis Club',
    chartData: [
      { day: 'Mon', swings: 215, perfectPercentage: 45, shotStability: 78, footworkStability: 82 },
      { day: 'Tue', swings: 0, perfectPercentage: 0, shotStability: null, footworkStability: null },
      { day: 'Wed', swings: 320, perfectPercentage: 55, shotStability: 85, footworkStability: 79 },
      { day: 'Thu', swings: 150, perfectPercentage: 60, shotStability: 88, footworkStability: 85 },
      { day: 'Fri', swings: 0, perfectPercentage: 0, shotStability: null, footworkStability: null },
      { day: 'Sat', swings: 410, perfectPercentage: 70, shotStability: 92, footworkStability: 88 },
      { day: 'Sun', swings: 145, perfectPercentage: 50, shotStability: 80, footworkStability: 75 },
    ],
    summary: [
      { name: 'Serve', value: 350, color: '#C4785A' },
      { name: 'Forehand', value: 540, color: '#F2EDE4' },
      { name: 'Backhand', value: 350, color: '#A09488' },
    ],
    totalSwings: 1240,
    totalDuration: '12h 30m',
    totalCalories: '1,240 kcal',
    avgHeartRate: '135 bpm',
    maxHeartRate: '172 bpm',
    serveDetails: [
      { label: '1st Serve Success', value: 68, color: 'bg-green-500' },
      { label: '2nd Serve Success', value: 85, color: 'bg-blue-500' },
      { label: 'Net Rate', value: 12, color: 'bg-yellow-500' },
      { label: 'Out Rate', value: 20, color: 'bg-red-500' },
    ],
    rallyData: {
      longestRally: 24,
      longestRallyDate: 'Oct 12',
      longestRunningDistance: '150m',
      longestRunningDistanceDate: 'Oct 12',
      over5Shots: 15,
      over5ShotsDate: 'Oct 12'
    }
  },
  month: {
    title: 'This Month Details',
    location: 'Multiple Locations',
    chartData: [
      { day: 'W1', swings: 1200, perfectPercentage: 50, shotStability: 80, footworkStability: 78 },
      { day: 'W2', swings: 1500, perfectPercentage: 55, shotStability: 85, footworkStability: 82 },
      { day: 'W3', swings: 800, perfectPercentage: 48, shotStability: 75, footworkStability: 70 },
      { day: 'W4', swings: 1240, perfectPercentage: 62, shotStability: 88, footworkStability: 85 },
    ],
    summary: [
      { name: 'Serve', value: 1200, color: '#C4785A' },
      { name: 'Forehand', value: 2100, color: '#F2EDE4' },
      { name: 'Backhand', value: 1440, color: '#A09488' },
    ],
    totalSwings: 4740,
    totalDuration: '45h 15m',
    totalCalories: '4,740 kcal',
    avgHeartRate: '132 bpm',
    maxHeartRate: '178 bpm',
    serveDetails: [
      { label: '1st Serve Success', value: 70, color: 'bg-green-500' },
      { label: '2nd Serve Success', value: 82, color: 'bg-blue-500' },
      { label: 'Net Rate', value: 15, color: 'bg-yellow-500' },
      { label: 'Out Rate', value: 18, color: 'bg-red-500' },
    ],
    rallyData: {
      longestRally: 32,
      longestRallyDate: 'Oct 18',
      longestRunningDistance: '210m',
      longestRunningDistanceDate: 'Oct 18',
      over5Shots: 68,
      over5ShotsDate: 'Oct 18'
    }
  },
  year: {
    title: 'This Year Details',
    location: 'Multiple Locations',
    chartData: [
      { day: 'Jan', swings: 4500, perfectPercentage: 45, shotStability: 75, footworkStability: 72 },
      { day: 'Feb', swings: 5200, perfectPercentage: 50, shotStability: 80, footworkStability: 78 },
      { day: 'Mar', swings: 4740, perfectPercentage: 55, shotStability: 85, footworkStability: 82 },
      { day: 'Apr', swings: 0, perfectPercentage: 0, shotStability: null, footworkStability: null },
      { day: 'May', swings: 0, perfectPercentage: 0, shotStability: null, footworkStability: null },
      { day: 'Jun', swings: 0, perfectPercentage: 0, shotStability: null, footworkStability: null },
      { day: 'Jul', swings: 0, perfectPercentage: 0, shotStability: null, footworkStability: null },
      { day: 'Aug', swings: 0, perfectPercentage: 0, shotStability: null, footworkStability: null },
      { day: 'Sep', swings: 0, perfectPercentage: 0, shotStability: null, footworkStability: null },
      { day: 'Oct', swings: 0, perfectPercentage: 0, shotStability: null, footworkStability: null },
      { day: 'Nov', swings: 0, perfectPercentage: 0, shotStability: null, footworkStability: null },
      { day: 'Dec', swings: 0, perfectPercentage: 0, shotStability: null, footworkStability: null },
    ],
    summary: [
      { name: 'Serve', value: 3800, color: '#C4785A' },
      { name: 'Forehand', value: 6500, color: '#F2EDE4' },
      { name: 'Backhand', value: 4140, color: '#A09488' },
    ],
    totalSwings: 14440,
    totalDuration: '120h 45m',
    totalCalories: '14,440 kcal',
    avgHeartRate: '130 bpm',
    maxHeartRate: '182 bpm',
    serveDetails: [
      { label: '1st Serve Success', value: 65, color: 'bg-green-500' },
      { label: '2nd Serve Success', value: 80, color: 'bg-blue-500' },
      { label: 'Net Rate', value: 18, color: 'bg-yellow-500' },
      { label: 'Out Rate', value: 22, color: 'bg-red-500' },
    ],
    rallyData: {
      longestRally: 45,
      longestRallyDate: 'Mar 05',
      longestRunningDistance: '320m',
      longestRunningDistanceDate: 'Mar 05',
      over5Shots: 340,
      over5ShotsDate: 'Mar 05'
    }
  }
};

export default function ThisWeekDetailsPage() {
  const [range, setRange] = useState<DataRange>('week');
  const [activeVideo, setActiveVideo] = useState<{ url: string, title: string } | null>(null);
  const [showPoster, setShowPoster] = useState(false);
  const [posterBg, setPosterBg] = useState<string | null>(null);
  const currentData = dataByRange[range];

  const handleImageUpload = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      const url = URL.createObjectURL(file);
      setPosterBg(url);
    }
  };

  const handleShare = async () => {
    if (navigator.share) {
      try {
        await navigator.share({
          title: 'My Tennis Stats',
          text: 'Check out my latest tennis performance!',
        });
      } catch (err) {
        console.error('Share failed:', err);
      }
    } else {
      alert('Sharing is not supported on this browser.');
    }
  };

  const handlePlayVideo = async (date: string, clipType: string, title: string) => {
    // TODO: Fetch video URL from database using date and clipType
    // Example API call:
    // const response = await fetch(`/api/media?date=${date}&type=${clipType}`);
    // const data = await response.json();
    // const videoUrl = data.url;

    // Placeholder video URL for now
    const mockVideoUrl = "https://www.w3schools.com/html/mov_bbb.mp4";
    setActiveVideo({ url: mockVideoUrl, title });
  };

  return (
    <PageTransition className="flex flex-col gap-6 p-4 pb-24">
      {/* Header */}
      <StaggerItem>
        <header className="flex items-center justify-between py-2">
          <div className="flex items-center gap-4">
            <Link href="/data" className="w-10 h-10 rounded-full bg-contrast/5 flex items-center justify-center hover:bg-contrast/10 transition-colors">
              <ArrowLeft size={20} />
            </Link>
            <h1 className="text-xl font-bold uppercase tracking-tight">{currentData.title}</h1>
          </div>
          <button 
            onClick={() => setShowPoster(true)}
            className="w-10 h-10 rounded-full bg-accent/10 text-accent flex items-center justify-center hover:bg-accent/20 transition-colors"
            title="Generate Poster"
          >
            <Share2 size={18} />
          </button>
        </header>
      </StaggerItem>

      {/* Time Range Selector */}
      <StaggerItem>
        <div className="flex bg-contrast/5 p-1 rounded-xl">
          {(['week', 'month', 'year'] as const).map((r) => (
            <button
              key={r}
              onClick={() => setRange(r)}
              className={`flex-1 py-2 text-sm font-bold uppercase tracking-wider rounded-lg transition-all ${
                range === r 
                  ? 'bg-surface text-contrast shadow-sm' 
                  : 'text-secondary hover:text-contrast'
              }`}
            >
              {r}
            </button>
          ))}
        </div>
      </StaggerItem>

      {/* Top Summary Stats */}
      <StaggerItem>
        <div className="grid grid-cols-2 gap-3">
          <div className="bg-surface border border-contrast/5 rounded-[14px] p-4 flex flex-col gap-1">
            <span className="text-[10px] text-secondary uppercase font-bold tracking-wider">Duration</span>
            <span className="font-display text-lg font-bold">{currentData.totalDuration}</span>
          </div>
          <div className="bg-surface border border-contrast/5 rounded-[14px] p-4 flex flex-col gap-1">
            <span className="text-[10px] text-secondary uppercase font-bold tracking-wider">Swings</span>
            <span className="font-display text-lg font-bold">{currentData.totalSwings.toLocaleString()}</span>
          </div>
          <div className="bg-surface border border-contrast/5 rounded-[14px] p-4 flex flex-col gap-1">
            <span className="text-[10px] text-secondary uppercase font-bold tracking-wider">Calories</span>
            <span className="font-display text-lg font-bold">{currentData.totalCalories}</span>
          </div>
          <div className="bg-surface border border-contrast/5 rounded-[14px] p-4 flex flex-col gap-1">
            <span className="text-[10px] text-secondary uppercase font-bold tracking-wider">Avg Heart Rate</span>
            <div className="flex flex-col">
              <span className="font-display text-lg font-bold">{currentData.avgHeartRate}</span>
              <span className="text-[10px] text-secondary">Max: {currentData.maxHeartRate}</span>
            </div>
          </div>
        </div>
      </StaggerItem>

      {/* Calendar Duration Distribution */}
      <StaggerItem>
        <section className="bg-surface border border-contrast/5 rounded-[14px] p-5">
          <div className="flex items-center gap-2 mb-6">
            <Calendar size={18} className="text-accent" />
            <h2 className="text-sm font-bold uppercase tracking-wider">Swing Distribution</h2>
          </div>
          <div className="h-[200px] w-full min-h-[200px]">
            <ResponsiveContainer width="100%" height="100%" minHeight={200} minWidth={100}>
              <ComposedChart data={currentData.chartData} margin={{ top: 0, right: 0, left: -20, bottom: 0 }}>
                <XAxis dataKey="day" axisLine={false} tickLine={false} tick={{ fontSize: 12, fill: '#A09488' }} />
                <YAxis yAxisId="left" axisLine={false} tickLine={false} tick={{ fontSize: 12, fill: '#A09488' }} />
                <YAxis yAxisId="right" orientation="right" axisLine={false} tickLine={false} tick={{ fontSize: 12, fill: '#A09488' }} tickFormatter={(val) => `${val}%`} />
                <Tooltip 
                  cursor={{ fill: '#ffffff10' }}
                  contentStyle={{ borderRadius: '8px', border: '1px solid rgba(255,255,255,0.05)', backgroundColor: '#201C18', color: '#F2EDE4', boxShadow: '0 4px 12px rgba(0,0,0,0.5)' }}
                  formatter={(value, name) => {
                    if (name === 'swings') return [`${value} swings`, 'Swings'];
                    if (name === 'perfectPercentage') return [`${value}%`, 'Perfect Swings'];
                    return [value, name];
                  }}
                />
                <Bar yAxisId="left" dataKey="swings" radius={[4, 4, 0, 0]}>
                  {currentData.chartData.map((entry, index) => (
                    <Cell key={`cell-${index}`} fill={entry.swings > 0 ? '#C4785A' : '#ffffff10'} />
                  ))}
                </Bar>
                <Line yAxisId="right" type="monotone" dataKey="perfectPercentage" stroke="#F2EDE4" strokeWidth={2} dot={{ r: 3, fill: '#F2EDE4' }} activeDot={{ r: 5 }} />
              </ComposedChart>
            </ResponsiveContainer>
          </div>
        </section>
      </StaggerItem>

      {/* Personal Record */}
      <StaggerItem>
        <section className="bg-surface border border-contrast/5 rounded-[14px] p-5">
          <div className="flex items-center gap-2 mb-6">
            <Repeat size={18} className="text-accent" />
            <h2 className="text-sm font-bold uppercase tracking-wider">Personal Record</h2>
          </div>
          
          <div className="flex flex-col gap-4">
            <div className="flex items-center justify-between">
              <div className="flex flex-col gap-0.5">
                <span className="text-sm font-medium">Longest Rally (Shots)</span>
                <div className="flex items-center gap-1 text-xs text-secondary">
                  <MapPin size={12} />
                  <span className="truncate max-w-[140px]">{currentData.location}</span>
                  <span>·</span>
                  <span>{currentData.rallyData.longestRallyDate}</span>
                </div>
              </div>
              <div className="flex items-center gap-3">
                <span className="font-mono font-bold">{currentData.rallyData.longestRally}</span>
                <button onClick={() => handlePlayVideo(currentData.rallyData.longestRallyDate, 'longest-rally', 'Longest Rally')} className="text-accent hover:text-accent/80 transition-colors">
                  <PlayCircle size={18} />
                </button>
              </div>
            </div>
            <div className="flex items-center justify-between">
              <div className="flex flex-col gap-0.5">
                <span className="text-sm font-medium">Longest Running Distance</span>
                <div className="flex items-center gap-1 text-xs text-secondary">
                  <MapPin size={12} />
                  <span className="truncate max-w-[140px]">{currentData.location}</span>
                  <span>·</span>
                  <span>{currentData.rallyData.longestRunningDistanceDate}</span>
                </div>
              </div>
              <div className="flex items-center gap-3">
                <span className="font-mono font-bold">{currentData.rallyData.longestRunningDistance}</span>
                <button onClick={() => handlePlayVideo(currentData.rallyData.longestRunningDistanceDate, 'longest-running-distance', 'Longest Running Distance')} className="text-accent hover:text-accent/80 transition-colors">
                  <PlayCircle size={18} />
                </button>
              </div>
            </div>
            <div className="flex items-center justify-between">
              <div className="flex flex-col gap-0.5">
                <span className="text-sm font-medium">Rallies over 5 shots</span>
                <div className="flex items-center gap-1 text-xs text-secondary">
                  <MapPin size={12} />
                  <span className="truncate max-w-[140px]">{currentData.location}</span>
                  <span>·</span>
                  <span>{currentData.rallyData.over5ShotsDate}</span>
                </div>
              </div>
              <div className="flex items-center gap-3">
                <span className="font-mono font-bold">{currentData.rallyData.over5Shots}</span>
                <button onClick={() => handlePlayVideo(currentData.rallyData.over5ShotsDate, 'rallies-over-5-shots', 'Rallies over 5 shots')} className="text-accent hover:text-accent/80 transition-colors">
                  <PlayCircle size={18} />
                </button>
              </div>
            </div>
          </div>
        </section>
      </StaggerItem>

      {/* Stability Trends */}
      <StaggerItem>
        <section className="bg-surface border border-contrast/5 rounded-[14px] p-5">
          <div className="flex items-center gap-2 mb-6">
            <TrendingUp size={18} className="text-accent" />
            <h2 className="text-sm font-bold uppercase tracking-wider">Stability Trends</h2>
          </div>
          <div className="h-[200px] w-full min-h-[200px]">
            <ResponsiveContainer width="100%" height="100%" minHeight={200} minWidth={100}>
              <LineChart data={currentData.chartData} margin={{ top: 5, right: 0, left: -20, bottom: 0 }}>
                <XAxis dataKey="day" axisLine={false} tickLine={false} tick={{ fontSize: 12, fill: '#A09488' }} />
                <YAxis axisLine={false} tickLine={false} tick={{ fontSize: 12, fill: '#A09488' }} domain={[0, 100]} tickFormatter={(val) => `${val}%`} />
                <Tooltip 
                  contentStyle={{ borderRadius: '8px', border: '1px solid rgba(255,255,255,0.05)', backgroundColor: '#201C18', color: '#F2EDE4', boxShadow: '0 4px 12px rgba(0,0,0,0.5)' }}
                  formatter={(value, name) => {
                    if (name === 'shotStability') return [`${value}%`, 'Shot Stability'];
                    if (name === 'footworkStability') return [`${value}%`, 'Footwork Stability'];
                    return [value, name];
                  }}
                />
                <Legend iconType="circle" wrapperStyle={{ fontSize: '12px' }} formatter={(value) => value === 'shotStability' ? 'Shot Stability' : 'Footwork Stability'} />
                <Line connectNulls type="monotone" dataKey="shotStability" name="shotStability" stroke="#C4785A" strokeWidth={2} dot={{ r: 3, fill: '#C4785A' }} activeDot={{ r: 5 }} />
                <Line connectNulls type="monotone" dataKey="footworkStability" name="footworkStability" stroke="#F2EDE4" strokeWidth={2} dot={{ r: 3, fill: '#F2EDE4' }} activeDot={{ r: 5 }} />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </section>
      </StaggerItem>

      {/* Summary Data */}
      <StaggerItem>
        <section className="bg-surface border border-contrast/5 rounded-[14px] p-5">
          <div className="flex items-center gap-2 mb-6">
            <PieChart size={18} className="text-accent" />
            <h2 className="text-sm font-bold uppercase tracking-wider">击球详情</h2>
          </div>
          
          <div className="w-full h-2 rounded-full overflow-hidden flex mb-6">
            {currentData.summary.map((item, index) => (
              <div 
                key={index}
                style={{ 
                  width: `${(item.value / currentData.totalSwings) * 100}%`,
                  backgroundColor: item.color 
                }}
                className="h-full"
              />
            ))}
          </div>
          
          <div className="flex flex-col gap-4">
            {currentData.summary.map((item, index) => (
              <div key={index} className="flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <div className="w-3 h-3 rounded-full" style={{ backgroundColor: item.color }} />
                  <span className="text-sm font-medium">{item.name}</span>
                </div>
                <div className="flex items-center gap-4">
                  <span className="font-mono font-bold">{item.value}</span>
                  <span className="text-xs text-secondary w-12 text-right">
                    {Math.round((item.value / currentData.totalSwings) * 100)}%
                  </span>
                </div>
              </div>
            ))}
            
            <div className="mt-2 pt-4 border-t border-contrast/5 flex justify-between items-center">
              <span className="text-sm font-bold uppercase text-secondary">Total Swings</span>
              <span className="font-display text-2xl font-bold">{currentData.totalSwings.toLocaleString()}</span>
            </div>
          </div>
        </section>
      </StaggerItem>

      {/* Video Player Modal */}
      {activeVideo && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/80 p-4 backdrop-blur-sm">
          <div className="w-full max-w-3xl bg-surface rounded-2xl overflow-hidden border border-contrast/10 shadow-2xl">
            <div className="flex items-center justify-between p-4 border-b border-contrast/10">
              <h3 className="font-bold">{activeVideo.title}</h3>
              <button onClick={() => setActiveVideo(null)} className="p-2 bg-contrast/5 rounded-full hover:bg-contrast/10 transition-colors">
                <X size={20} />
              </button>
            </div>
            <div className="aspect-video bg-black relative">
              <video 
                src={activeVideo.url} 
                controls 
                autoPlay 
                className="w-full h-full object-contain" 
              />
            </div>
          </div>
        </div>
      )}

      {/* Poster Modal */}
      {showPoster && (
        <div className="fixed inset-0 z-50 flex flex-col bg-base animate-in fade-in slide-in-from-bottom-4 duration-300">
          {/* Top Bar */}
          <div className="flex items-center justify-between p-4 border-b border-contrast/5 bg-surface/50 backdrop-blur-md">
            <button onClick={() => setShowPoster(false)} className="p-2 -ml-2 hover:bg-contrast/5 rounded-full transition-colors">
              <ArrowLeft size={24} />
            </button>
            <span className="font-bold uppercase tracking-wider text-sm">Share Poster</span>
            <div className="w-10" /> {/* Spacer */}
          </div>

          {/* Poster Preview Area */}
          <div className="flex-1 overflow-y-auto flex flex-col items-center justify-center p-6 bg-contrast/[0.02]">
            <div id="poster-node" className="w-full max-w-sm aspect-[9/16] relative rounded-3xl overflow-hidden shadow-2xl bg-surface border border-contrast/10 flex flex-col">
              {posterBg && (
                <Image 
                  src={posterBg} 
                  alt="Poster Background" 
                  fill 
                  className="object-cover opacity-40 mix-blend-luminosity"
                />
              )}
              <div className="relative z-10 flex flex-col h-full p-8 text-contrast">
                <div className="mb-auto pt-4">
                  <h2 className="text-4xl font-display font-bold uppercase tracking-tight leading-none mb-2">
                    {currentData.title}
                  </h2>
                  <p className="text-lg font-mono opacity-60">{currentData.location}</p>
                </div>
                
                <div className="flex items-end justify-between mb-8">
                  <div>
                    <p className="text-sm uppercase tracking-wider opacity-60 mb-1">Swings</p>
                    <p className="text-6xl font-display font-bold text-accent leading-none">{currentData.totalSwings.toLocaleString()}</p>
                  </div>
                  <div className="text-right">
                    <p className="text-sm uppercase tracking-wider opacity-60 mb-1">Duration</p>
                    <p className="text-3xl font-mono font-bold leading-none">{currentData.totalDuration}</p>
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-4 mb-8">
                  <div className="bg-contrast/5 backdrop-blur-md rounded-xl p-4 border border-contrast/5">
                    <p className="text-[10px] uppercase tracking-wider opacity-60 mb-1">Calories</p>
                    <p className="text-xl font-bold">{currentData.totalCalories}</p>
                  </div>
                  <div className="bg-contrast/5 backdrop-blur-md rounded-xl p-4 border border-contrast/5">
                    <p className="text-[10px] uppercase tracking-wider opacity-60 mb-1">Avg Heart Rate</p>
                    <p className="text-xl font-bold">{currentData.avgHeartRate}</p>
                  </div>
                </div>
              </div>
            </div>
          </div>

          {/* Bottom Toolbar */}
          <div className="p-4 bg-surface border-t border-contrast/5 flex flex-col gap-4 pb-safe">
            {/* Background Selectors */}
            <div className="flex gap-3 overflow-x-auto pb-2 scrollbar-hide">
              <button onClick={() => setPosterBg(null)} className={`flex-none flex flex-col items-center gap-1.5 p-2 rounded-xl border ${!posterBg ? 'border-accent bg-accent/5 text-accent' : 'border-contrast/10 text-secondary'}`}>
                <div className="w-10 h-10 rounded-full bg-contrast/5 flex items-center justify-center"><X size={18} /></div>
                <span className="text-[10px] font-bold uppercase">Default</span>
              </button>
              <button onClick={() => document.getElementById('bg-upload')?.click()} className={`flex-none flex flex-col items-center gap-1.5 p-2 rounded-xl border ${posterBg && !posterBg.includes('picsum') ? 'border-accent bg-accent/5 text-accent' : 'border-contrast/10 text-secondary'}`}>
                <div className="w-10 h-10 rounded-full bg-contrast/5 flex items-center justify-center"><Upload size={18} /></div>
                <span className="text-[10px] font-bold uppercase">Album</span>
              </button>
              <button onClick={() => setPosterBg('https://picsum.photos/seed/highlight/800/1422')} className={`flex-none flex flex-col items-center gap-1.5 p-2 rounded-xl border ${posterBg?.includes('picsum') ? 'border-accent bg-accent/5 text-accent' : 'border-contrast/10 text-secondary'}`}>
                <div className="w-10 h-10 rounded-full bg-contrast/5 flex items-center justify-center"><Sparkles size={18} /></div>
                <span className="text-[10px] font-bold uppercase">Highlights</span>
              </button>
              <input type="file" id="bg-upload" className="hidden" accept="image/*" onChange={handleImageUpload} />
            </div>

            {/* Action Buttons */}
            <div className="flex gap-3">
              <button 
                onClick={() => { alert('Poster saved to camera roll!'); setShowPoster(false); }}
                className="flex-1 flex items-center justify-center gap-2 h-12 rounded-full bg-contrast/5 text-contrast font-bold hover:bg-contrast/10 transition-colors"
              >
                <Download size={20} />
                Save
              </button>
              <button 
                onClick={handleShare}
                className="flex-1 flex items-center justify-center gap-2 h-12 rounded-full bg-accent text-white font-bold hover:bg-accent/90 transition-colors"
              >
                <Share2 size={20} />
                Share
              </button>
            </div>
          </div>
        </div>
      )}

    </PageTransition>
  );
}
