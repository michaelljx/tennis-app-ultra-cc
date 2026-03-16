'use client';

import { ArrowLeft, Clock, Activity, MapPin, Zap, Target, TrendingUp, Award, Video, Play, ChevronRight, X, Share2, Download, Upload, Sparkles } from 'lucide-react';
import Link from 'next/link';
import Image from 'next/image';
import { PageTransition, StaggerItem } from '@/components/PageTransition';
import { useParams } from 'next/navigation';
import { useState } from 'react';
import { LineChart, Line, XAxis, YAxis, Tooltip, ResponsiveContainer, AreaChart, Area, CartesianGrid } from 'recharts';

// Mock data for the report
const reportData = {
  date: 'Today, 10:00 AM',
  location: 'Central Park Tennis Club',
  type: 'Training Session',
  score: 85,
  metrics: {
    duration: '1h 30m',
    swings: 450,
    calories: '850 kcal',
    distance: '2.1 km',
  },
  performance: {
    avgSpeed: '110 km/h',
    maxSpeed: '165 km/h',
    sweetSpot: '72%',
    consistency: '88%',
  },
  shotDistribution: [
    { name: 'Forehand', value: 45, color: 'bg-accent' },
    { name: 'Backhand', value: 35, color: 'bg-premium' },
    { name: 'Serve', value: 20, color: 'bg-tennis-yellow' },
  ],
  speedData: [
    { time: '10:00', value: 85 },
    { time: '10:15', value: 110 },
    { time: '10:30', value: 125 },
    { time: '10:45', value: 115 },
    { time: '11:00', value: 140 },
    { time: '11:15', value: 165 },
    { time: '11:30', value: 130 },
  ],
  insights: [
    {
      title: 'Excellent Forehand Power',
      description: 'Your forehand speed peaked at 165 km/h today, which is 15% higher than your average.',
      icon: <Zap size={18} className="text-accent" />,
      bgColor: 'bg-accent/10'
    },
    {
      title: 'Consistent Sweet Spot',
      description: 'You hit the sweet spot on 72% of your shots, showing great focus and timing.',
      icon: <Target size={18} className="text-green-400" />,
      bgColor: 'bg-green-400/10'
    }
  ]
};

const postureData = {
  date: 'Today, 14:00 PM',
  location: 'Central Park Tennis Club',
  type: 'Posture Analysis',
  score: 92,
  metrics: {
    duration: '45m',
    swings: 120,
    calories: '320 kcal',
    distance: '0.5 km',
  },
  performance: {
    forehand: {
      swings: 72,
      percentage: '60%',
      balance: '94%',
      rotation: '88%',
      followThrough: '91%',
      kneeBend: '85%',
      postureDistribution: [
        { name: 'Perfect', value: 70, color: 'bg-green-400' },
        { name: 'Good', value: 20, color: 'bg-blue-400' },
        { name: 'Needs Work', value: 10, color: 'bg-red-400' },
      ],
    },
    backhand: {
      swings: 48,
      percentage: '40%',
      balance: '89%',
      rotation: '82%',
      followThrough: '85%',
      kneeBend: '78%',
      postureDistribution: [
        { name: 'Perfect', value: 55, color: 'bg-green-400' },
        { name: 'Good', value: 35, color: 'bg-blue-400' },
        { name: 'Needs Work', value: 10, color: 'bg-red-400' },
      ],
    }
  },
  stabilityData: [
    { time: '14:00', value: 85 },
    { time: '14:10', value: 90 },
    { time: '14:20', value: 95 },
    { time: '14:30', value: 92 },
    { time: '14:40', value: 88 },
    { time: '14:45', value: 94 },
  ],
  insights: [
    {
      title: 'Great Core Rotation',
      description: 'Your core rotation during forehands was excellent, leading to better power transfer.',
      icon: <TrendingUp size={18} className="text-green-400" />,
      bgColor: 'bg-green-400/10'
    },
    {
      title: 'Improve Knee Bend on Serves',
      description: 'Your knee bend on serves was slightly shallow. Focus on dropping your hips more for explosive power.',
      icon: <Activity size={18} className="text-red-400" />,
      bgColor: 'bg-red-400/10'
    }
  ]
};

export default function ReportPage() {
  const params = useParams();
  const id = params.id as string;
  const [postureType, setPostureType] = useState<'forehand' | 'backhand'>('forehand');
  const [activeVideo, setActiveVideo] = useState<{ url: string, title: string } | null>(null);
  const [showPoster, setShowPoster] = useState(false);
  const [posterBg, setPosterBg] = useState<string | null>(null);
  
  const isPosture = id === 'posture';
  const data = isPosture ? postureData : reportData;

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
  const displayDate = id === 'yesterday' ? 'Yesterday, 14:00 PM' : data.date;

  const handlePlayVideo = async (date: string, title: string) => {
    // TODO: Fetch video URL from database using date and report type
    // Example API call:
    // const response = await fetch(`/api/media?date=${date}&type=${isPosture ? 'posture' : 'session'}`);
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
            <h1 className="text-xl font-bold uppercase tracking-tight">{isPosture ? 'Posture Report' : 'Session Report'}</h1>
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

      {/* Session Info */}
      <StaggerItem>
        <div className="bg-surface border border-contrast/5 rounded-[14px] p-5">
          <div className="flex justify-between items-start mb-4">
            <h2 className="text-lg font-bold">{data.type}</h2>
            <div className="bg-accent text-base text-sm font-bold px-3 py-1 rounded-full flex items-center gap-1">
              <Award size={14} />
              Score: {data.score}
            </div>
          </div>
          <div className="flex flex-col gap-3">
            <div className="flex items-center gap-3 text-sm text-secondary">
              <Clock size={16} />
              <span>{displayDate}</span>
            </div>
            <div className="flex items-center gap-3 text-sm text-secondary">
              <MapPin size={16} />
              <span>{data.location}</span>
            </div>
          </div>
        </div>
      </StaggerItem>

      {/* Video Display Section */}
      <StaggerItem>
        <div className="bg-surface border border-contrast/5 rounded-[14px] p-5">
          <div className="flex justify-between items-center mb-4">
            <h3 className="text-sm font-bold uppercase tracking-wider flex items-center gap-2">
              <Video size={16} className="text-accent" />
              {isPosture ? 'Posture Analysis Video' : 'Session Video'}
            </h3>
            {!isPosture && (
              <Link href={`/profile/media?date=${encodeURIComponent(data.date)}`} className="text-xs font-bold text-accent flex items-center hover:opacity-80 transition-opacity">
                View All <ChevronRight size={14} />
              </Link>
            )}
          </div>
          
          <button onClick={() => handlePlayVideo(data.date, isPosture ? 'Posture Analysis Video' : 'Session Video')} className="w-full block relative aspect-video rounded-[10px] overflow-hidden group text-left">
            <Image 
              src={isPosture ? "https://picsum.photos/seed/posture/800/450" : "https://picsum.photos/seed/tennis1/800/450"} 
              alt={isPosture ? "Posture Analysis Video" : "Session Video"} 
              fill 
              referrerPolicy="no-referrer"
              className="object-cover group-hover:scale-105 transition-transform duration-500"
            />
            <div className="absolute inset-0 bg-black/20 group-hover:bg-black/40 transition-colors flex items-center justify-center">
              <div className="w-12 h-12 rounded-full bg-black/40 backdrop-blur-sm flex items-center justify-center text-white shadow-lg transform group-hover:scale-110 transition-transform">
                <Play size={24} className="ml-1 fill-white" />
              </div>
            </div>
            <div className="absolute bottom-2 right-2 bg-black/70 backdrop-blur-md text-white text-[10px] font-bold px-2 py-1 rounded-md">
              {isPosture ? data.date : data.metrics.duration}
            </div>
          </button>
        </div>
      </StaggerItem>

      {/* Key Metrics */}
      <StaggerItem>
        <div className="grid grid-cols-2 gap-3">
          <div className="bg-surface border border-contrast/5 rounded-[14px] p-4 flex flex-col gap-1">
            <span className="text-[10px] text-secondary uppercase font-bold tracking-wider">Duration</span>
            <span className="font-display text-xl font-bold">{data.metrics.duration}</span>
          </div>
          <div className="bg-surface border border-contrast/5 rounded-[14px] p-4 flex flex-col gap-1">
            <span className="text-[10px] text-secondary uppercase font-bold tracking-wider">Swings</span>
            <span className="font-display text-xl font-bold">{data.metrics.swings}</span>
          </div>
          <div className="bg-surface border border-contrast/5 rounded-[14px] p-4 flex flex-col gap-1">
            <span className="text-[10px] text-secondary uppercase font-bold tracking-wider">Calories</span>
            <span className="font-display text-xl font-bold">{data.metrics.calories}</span>
          </div>
          <div className="bg-surface border border-contrast/5 rounded-[14px] p-4 flex flex-col gap-1">
            <span className="text-[10px] text-secondary uppercase font-bold tracking-wider">Distance</span>
            <span className="font-display text-xl font-bold">{data.metrics.distance}</span>
          </div>
        </div>
      </StaggerItem>

      {/* Performance Stats */}
      <StaggerItem>
        <div className="bg-surface border border-contrast/5 rounded-[14px] p-5">
          <div className="flex justify-between items-center mb-4">
            <h3 className="text-sm font-bold uppercase tracking-wider">{isPosture ? 'Posture Metrics' : 'Performance'}</h3>
          </div>
          {isPosture && (
            <div className="grid grid-cols-2 gap-3 mb-6">
              <button 
                onClick={() => setPostureType('forehand')}
                className={`flex flex-col items-center justify-center p-3 rounded-xl border-2 transition-all ${postureType === 'forehand' ? 'border-accent bg-accent/5' : 'border-contrast/5 hover:border-contrast/10'}`}
              >
                <span className="font-bold text-sm">Forehand</span>
                <span className="text-xs text-secondary mt-1">{postureData.performance.forehand.swings} swings ({postureData.performance.forehand.percentage})</span>
              </button>
              <button 
                onClick={() => setPostureType('backhand')}
                className={`flex flex-col items-center justify-center p-3 rounded-xl border-2 transition-all ${postureType === 'backhand' ? 'border-accent bg-accent/5' : 'border-contrast/5 hover:border-contrast/10'}`}
              >
                <span className="font-bold text-sm">Backhand</span>
                <span className="text-xs text-secondary mt-1">{postureData.performance.backhand.swings} swings ({postureData.performance.backhand.percentage})</span>
              </button>
            </div>
          )}
          <div className="grid grid-cols-2 gap-y-6 gap-x-4">
            {isPosture ? (
              <>
                <div className="col-span-2 mb-2">
                  <div className="w-full h-3 rounded-full overflow-hidden flex mb-4">
                    {postureData.performance[postureType].postureDistribution.map((item, index) => (
                      <div 
                        key={index} 
                        className={`h-full ${item.color}`} 
                        style={{ width: `${item.value}%` }}
                      />
                    ))}
                  </div>
                  <div className="flex justify-between">
                    {postureData.performance[postureType].postureDistribution.map((item, index) => (
                      <div key={index} className="flex items-center gap-2">
                        <div className={`w-2 h-2 rounded-full ${item.color}`} />
                        <span className="text-xs font-bold">{item.name}</span>
                        <span className="text-xs text-secondary">{item.value}%</span>
                      </div>
                    ))}
                  </div>
                </div>
                <div>
                  <p className="text-[10px] text-secondary uppercase font-bold tracking-wider mb-1">Balance</p>
                  <p className="font-mono text-lg font-bold">{postureData.performance[postureType].balance}</p>
                </div>
                <div>
                  <p className="text-[10px] text-secondary uppercase font-bold tracking-wider mb-1">Core Rotation</p>
                  <p className="font-mono text-lg font-bold text-accent">{postureData.performance[postureType].rotation}</p>
                </div>
                <div>
                  <p className="text-[10px] text-secondary uppercase font-bold tracking-wider mb-1">Follow Through</p>
                  <p className="font-mono text-lg font-bold">{postureData.performance[postureType].followThrough}</p>
                </div>
                <div>
                  <p className="text-[10px] text-secondary uppercase font-bold tracking-wider mb-1">Knee Bend</p>
                  <p className="font-mono text-lg font-bold">{postureData.performance[postureType].kneeBend}</p>
                </div>
              </>
            ) : (
              <>
                <div className="col-span-2 mb-2">
                  <div className="w-full h-3 rounded-full overflow-hidden flex mb-4">
                    {reportData.shotDistribution.map((item, index) => (
                      <div 
                        key={index} 
                        className={`h-full ${item.color}`} 
                        style={{ width: `${item.value}%` }}
                      />
                    ))}
                  </div>
                  <div className="flex justify-between">
                    {reportData.shotDistribution.map((item, index) => (
                      <div key={index} className="flex items-center gap-2">
                        <div className={`w-2 h-2 rounded-full ${item.color}`} />
                        <span className="text-xs font-bold">{item.name}</span>
                        <span className="text-xs text-secondary">{item.value}%</span>
                      </div>
                    ))}
                  </div>
                </div>
                <div>
                  <p className="text-[10px] text-secondary uppercase font-bold tracking-wider mb-1">Avg Speed</p>
                  <p className="font-mono text-lg font-bold">{reportData.performance.avgSpeed}</p>
                </div>
                <div>
                  <p className="text-[10px] text-secondary uppercase font-bold tracking-wider mb-1">Max Speed</p>
                  <p className="font-mono text-lg font-bold text-accent">{reportData.performance.maxSpeed}</p>
                </div>
                <div>
                  <p className="text-[10px] text-secondary uppercase font-bold tracking-wider mb-1">Sweet Spot</p>
                  <p className="font-mono text-lg font-bold">{reportData.performance.sweetSpot}</p>
                </div>
                <div>
                  <p className="text-[10px] text-secondary uppercase font-bold tracking-wider mb-1">Consistency</p>
                  <p className="font-mono text-lg font-bold">{reportData.performance.consistency}</p>
                </div>
              </>
            )}
          </div>
        </div>
      </StaggerItem>



      {/* Speed Chart */}
      <StaggerItem>
        <div className="bg-surface border border-contrast/5 rounded-[14px] p-5">
          <div className="flex items-center gap-2 mb-6">
            <Activity size={18} className="text-accent" />
            <h3 className="text-sm font-bold uppercase tracking-wider">{isPosture ? 'Stability Over Time' : 'Swing Speed Over Time'}</h3>
          </div>
          <div className="h-[200px] w-full">
            <ResponsiveContainer width="100%" height="100%">
              <AreaChart data={isPosture ? postureData.stabilityData : reportData.speedData} margin={{ top: 10, right: 0, left: -20, bottom: 0 }}>
                <defs>
                  <linearGradient id="colorSpeed" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor={isPosture ? "#4ade80" : "#C4785A"} stopOpacity={0.3}/>
                    <stop offset="95%" stopColor={isPosture ? "#4ade80" : "#C4785A"} stopOpacity={0}/>
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#ffffff10" />
                <XAxis dataKey="time" axisLine={false} tickLine={false} tick={{ fontSize: 10, fill: '#A09488' }} dy={10} />
                <YAxis axisLine={false} tickLine={false} tick={{ fontSize: 10, fill: '#A09488' }} />
                <Tooltip 
                  contentStyle={{ borderRadius: '8px', border: '1px solid rgba(255,255,255,0.05)', backgroundColor: '#201C18', color: '#F2EDE4', boxShadow: '0 4px 12px rgba(0,0,0,0.5)' }}
                  labelStyle={{ fontWeight: 'bold', color: '#F2EDE4', marginBottom: '4px' }}
                />
                <Area type="monotone" dataKey="value" stroke={isPosture ? "#4ade80" : "#C4785A"} strokeWidth={3} fillOpacity={1} fill="url(#colorSpeed)" />
              </AreaChart>
            </ResponsiveContainer>
          </div>
        </div>
      </StaggerItem>

      {/* Physical Condition */}
      {!isPosture && (
        <StaggerItem>
          <div className="flex flex-col gap-3">
            <h3 className="text-sm font-bold uppercase tracking-wider text-secondary mb-1">Physical Condition</h3>
            
            {/* Heart Rate */}
            <div className="bg-surface border border-contrast/5 rounded-[14px] p-5">
              <div className="flex justify-between items-end mb-6">
                <div>
                  <div className="font-display text-5xl font-bold text-accent">142</div>
                  <div className="text-[10px] text-secondary uppercase font-bold tracking-wider mt-1">Avg Heart Rate (bpm)</div>
                </div>
                <div className="text-right">
                  <div className="font-display text-3xl font-bold text-red-400">176</div>
                  <div className="text-[10px] text-secondary uppercase font-bold tracking-wider mt-1">Peak Heart Rate (bpm)</div>
                </div>
              </div>

              <div className="flex flex-col gap-3 mb-6">
                <div className="flex items-center gap-3 text-xs">
                  <div className="w-24 text-secondary font-medium">Low Intensity</div>
                  <div className="flex-1 h-1.5 bg-contrast/5 rounded-full overflow-hidden">
                    <div className="h-full bg-secondary rounded-full" style={{ width: '10%' }}></div>
                  </div>
                  <div className="w-8 text-right font-mono">8m</div>
                </div>
                <div className="flex items-center gap-3 text-xs">
                  <div className="w-24 text-secondary font-medium">Fat Burn</div>
                  <div className="flex-1 h-1.5 bg-contrast/5 rounded-full overflow-hidden">
                    <div className="h-full bg-green-400 rounded-full" style={{ width: '25%' }}></div>
                  </div>
                  <div className="w-8 text-right font-mono">22m</div>
                </div>
                <div className="flex items-center gap-3 text-xs">
                  <div className="w-24 text-secondary font-medium">Aerobic</div>
                  <div className="flex-1 h-1.5 bg-contrast/5 rounded-full overflow-hidden">
                    <div className="h-full bg-accent rounded-full" style={{ width: '40%' }}></div>
                  </div>
                  <div className="w-8 text-right font-mono">31m</div>
                </div>
                <div className="flex items-center gap-3 text-xs">
                  <div className="w-24 text-secondary font-medium">Sprint</div>
                  <div className="flex-1 h-1.5 bg-contrast/5 rounded-full overflow-hidden">
                    <div className="h-full bg-red-400 rounded-full" style={{ width: '25%' }}></div>
                  </div>
                  <div className="w-8 text-right font-mono">21m</div>
                </div>
              </div>

              <p className="text-xs text-secondary leading-relaxed">
                Spent <span className="font-bold text-contrast">31 minutes</span> in the aerobic zone — the golden zone for improving endurance.
              </p>
            </div>

            {/* Calories & Training Volume */}
            <div className="grid grid-cols-2 gap-3">
              <div className="bg-surface border border-contrast/5 rounded-[14px] p-5 flex flex-col justify-between">
                <div>
                  <div className="text-[10px] text-secondary uppercase font-bold tracking-wider mb-2">Calories Burned</div>
                  <div className="font-display text-4xl font-bold mb-1">614</div>
                  <div className="text-xs text-secondary">kcal</div>
                </div>
                <div className="mt-6">
                  <div className="text-[10px] text-secondary uppercase font-bold tracking-wider mb-1">Equivalent to jogging</div>
                  <div className="text-lg font-bold text-green-400">~52 mins</div>
                </div>
              </div>
              
              <div className="bg-surface border border-contrast/5 rounded-[14px] p-5 flex flex-col justify-between">
                <div>
                  <div className="text-[10px] text-secondary uppercase font-bold tracking-wider mb-2">Recent Volume</div>
                  <div className="h-[60px] w-full mt-2">
                    <ResponsiveContainer width="100%" height="100%">
                      <LineChart data={[{v: 30}, {v: 45}, {v: 50}, {v: 70}]}>
                        <Line type="monotone" dataKey="v" stroke="#C4785A" strokeWidth={2} dot={{r: 3, fill: '#C4785A', strokeWidth: 0}} />
                      </LineChart>
                    </ResponsiveContainer>
                  </div>
                  <div className="text-[10px] text-secondary mt-2">mins / session</div>
                </div>
                <div className="mt-2 flex items-center gap-1 text-green-400">
                  <TrendingUp size={14} />
                  <span className="text-sm font-bold">Steady Growth</span>
                </div>
              </div>
            </div>

            {/* Recovery Suggestions */}
            <div className="bg-surface border border-contrast/5 rounded-[14px] p-5">
              <h4 className="text-[10px] text-secondary uppercase font-bold tracking-wider mb-4">Recovery Suggestions</h4>
              <ul className="flex flex-col gap-3">
                <li className="flex gap-3 items-start">
                  <div className="w-4 h-4 rounded-full border-2 border-accent/30 flex items-center justify-center shrink-0 mt-0.5">
                    <div className="w-1.5 h-1.5 rounded-full bg-accent"></div>
                  </div>
                  <span className="text-sm">Hydrate 600-800ml within 30 mins after exercise</span>
                </li>
                <li className="flex gap-3 items-start">
                  <div className="w-4 h-4 rounded-full border-2 border-accent/30 flex items-center justify-center shrink-0 mt-0.5">
                    <div className="w-1.5 h-1.5 rounded-full bg-accent"></div>
                  </div>
                  <span className="text-sm">Stretch for 10 mins, focusing on hamstrings and shoulders</span>
                </li>
                <li className="flex gap-3 items-start">
                  <div className="w-4 h-4 rounded-full border-2 border-accent/30 flex items-center justify-center shrink-0 mt-0.5">
                    <div className="w-1.5 h-1.5 rounded-full bg-accent"></div>
                  </div>
                  <span className="text-sm">Next session recommended interval ≥ 24 hours</span>
                </li>
              </ul>
            </div>
          </div>
        </StaggerItem>
      )}

      {/* Session Insights */}
      <StaggerItem>
        <div className="flex flex-col gap-3">
          <h3 className="text-sm font-bold uppercase tracking-wider text-secondary mb-1">Session Insights</h3>
          {data.insights.map((insight, index) => (
            <div key={index} className="border border-contrast/5 rounded-[14px] p-4 bg-surface flex gap-4 items-start">
              <div className={`w-10 h-10 rounded-full ${insight.bgColor} flex items-center justify-center shrink-0`}>
                {insight.icon}
              </div>
              <div>
                <h4 className="font-bold text-sm mb-1">{insight.title}</h4>
                <p className="text-xs text-secondary leading-relaxed">{insight.description}</p>
              </div>
            </div>
          ))}
        </div>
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
                    {data.type}
                  </h2>
                  <p className="text-lg font-mono opacity-60">{data.date}</p>
                </div>
                
                <div className="flex items-end justify-between mb-8">
                  <div>
                    <p className="text-sm uppercase tracking-wider opacity-60 mb-1">Score</p>
                    <p className="text-6xl font-display font-bold text-accent leading-none">{data.score}</p>
                  </div>
                  <div className="text-right">
                    <p className="text-sm uppercase tracking-wider opacity-60 mb-1">Duration</p>
                    <p className="text-3xl font-mono font-bold leading-none">{data.metrics.duration}</p>
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-4 mb-8">
                  <div className="bg-contrast/5 backdrop-blur-md rounded-xl p-4 border border-contrast/5">
                    <p className="text-[10px] uppercase tracking-wider opacity-60 mb-1">Swings</p>
                    <p className="text-xl font-bold">{data.metrics.swings}</p>
                  </div>
                  <div className="bg-contrast/5 backdrop-blur-md rounded-xl p-4 border border-contrast/5">
                    <p className="text-[10px] uppercase tracking-wider opacity-60 mb-1">Calories</p>
                    <p className="text-xl font-bold">{data.metrics.calories}</p>
                  </div>
                </div>

                <div className="flex items-center gap-3 text-sm opacity-60">
                  <MapPin size={16} />
                  <span>{data.location}</span>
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
