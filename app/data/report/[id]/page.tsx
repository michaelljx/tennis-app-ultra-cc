'use client';

import { ArrowLeft, Clock, Activity, MapPin, Zap, Target, TrendingUp, Award } from 'lucide-react';
import Link from 'next/link';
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
    { name: 'Forehand', value: 45, color: 'bg-primary' },
    { name: 'Backhand', value: 35, color: 'bg-black' },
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
      icon: <Zap size={18} className="text-primary" />,
      bgColor: 'bg-primary/10'
    },
    {
      title: 'Consistent Sweet Spot',
      description: 'You hit the sweet spot on 72% of your shots, showing great focus and timing.',
      icon: <Target size={18} className="text-green-500" />,
      bgColor: 'bg-green-500/10'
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
        { name: 'Perfect', value: 70, color: 'bg-green-500' },
        { name: 'Good', value: 20, color: 'bg-blue-500' },
        { name: 'Needs Work', value: 10, color: 'bg-red-500' },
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
        { name: 'Perfect', value: 55, color: 'bg-green-500' },
        { name: 'Good', value: 35, color: 'bg-blue-500' },
        { name: 'Needs Work', value: 10, color: 'bg-red-500' },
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
      icon: <TrendingUp size={18} className="text-green-500" />,
      bgColor: 'bg-green-500/10'
    },
    {
      title: 'Improve Knee Bend on Serves',
      description: 'Your knee bend on serves was slightly shallow. Focus on dropping your hips more for explosive power.',
      icon: <Activity size={18} className="text-red-500" />,
      bgColor: 'bg-red-500/10'
    }
  ]
};

export default function ReportPage() {
  const params = useParams();
  const id = params.id as string;
  const [postureType, setPostureType] = useState<'forehand' | 'backhand'>('forehand');
  
  const isPosture = id === 'posture';
  const data = isPosture ? postureData : reportData;
  const displayDate = id === 'yesterday' ? 'Yesterday, 14:00 PM' : data.date;

  return (
    <PageTransition className="flex flex-col gap-6 p-4 pb-24">
      {/* Header */}
      <StaggerItem>
        <header className="flex items-center justify-between py-2">
          <div className="flex items-center gap-4">
            <Link href="/data" className="w-10 h-10 rounded-full bg-black/5 flex items-center justify-center hover:bg-black/10 transition-colors">
              <ArrowLeft size={20} />
            </Link>
            <h1 className="text-xl font-bold uppercase tracking-tight">{isPosture ? 'Posture Report' : 'Session Report'}</h1>
          </div>
          <div className="bg-primary text-white text-sm font-bold px-3 py-1 rounded-full flex items-center gap-1">
            <Award size={14} />
            Score: {data.score}
          </div>
        </header>
      </StaggerItem>

      {/* Session Info */}
      <StaggerItem>
        <div className="bg-white border border-black/10 rounded-[14px] p-5">
          <h2 className="text-lg font-bold mb-4">{data.type}</h2>
          <div className="flex flex-col gap-3">
            <div className="flex items-center gap-3 text-sm text-text-secondary">
              <Clock size={16} />
              <span>{displayDate}</span>
            </div>
            <div className="flex items-center gap-3 text-sm text-text-secondary">
              <MapPin size={16} />
              <span>{data.location}</span>
            </div>
          </div>
        </div>
      </StaggerItem>

      {/* Key Metrics */}
      <StaggerItem>
        <div className="grid grid-cols-2 gap-3">
          <div className="bg-white border border-black/10 rounded-[14px] p-4 flex flex-col gap-1">
            <span className="text-[10px] text-text-secondary uppercase font-bold tracking-wider">Duration</span>
            <span className="font-display text-xl font-bold">{data.metrics.duration}</span>
          </div>
          <div className="bg-white border border-black/10 rounded-[14px] p-4 flex flex-col gap-1">
            <span className="text-[10px] text-text-secondary uppercase font-bold tracking-wider">Swings</span>
            <span className="font-display text-xl font-bold">{data.metrics.swings}</span>
          </div>
          <div className="bg-white border border-black/10 rounded-[14px] p-4 flex flex-col gap-1">
            <span className="text-[10px] text-text-secondary uppercase font-bold tracking-wider">Calories</span>
            <span className="font-display text-xl font-bold">{data.metrics.calories}</span>
          </div>
          <div className="bg-white border border-black/10 rounded-[14px] p-4 flex flex-col gap-1">
            <span className="text-[10px] text-text-secondary uppercase font-bold tracking-wider">Distance</span>
            <span className="font-display text-xl font-bold">{data.metrics.distance}</span>
          </div>
        </div>
      </StaggerItem>

      {/* Performance Stats */}
      <StaggerItem>
        <div className="bg-white border border-black/10 rounded-[14px] p-5">
          <div className="flex justify-between items-center mb-4">
            <h3 className="text-sm font-bold uppercase tracking-wider">{isPosture ? 'Posture Metrics' : 'Performance'}</h3>
          </div>
          {isPosture && (
            <div className="grid grid-cols-2 gap-3 mb-6">
              <button 
                onClick={() => setPostureType('forehand')}
                className={`flex flex-col items-center justify-center p-3 rounded-xl border-2 transition-all ${postureType === 'forehand' ? 'border-primary bg-primary/5' : 'border-black/5 hover:border-black/10'}`}
              >
                <span className="font-bold text-sm">Forehand</span>
                <span className="text-xs text-text-secondary mt-1">{postureData.performance.forehand.swings} swings ({postureData.performance.forehand.percentage})</span>
              </button>
              <button 
                onClick={() => setPostureType('backhand')}
                className={`flex flex-col items-center justify-center p-3 rounded-xl border-2 transition-all ${postureType === 'backhand' ? 'border-primary bg-primary/5' : 'border-black/5 hover:border-black/10'}`}
              >
                <span className="font-bold text-sm">Backhand</span>
                <span className="text-xs text-text-secondary mt-1">{postureData.performance.backhand.swings} swings ({postureData.performance.backhand.percentage})</span>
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
                        <span className="text-xs text-text-secondary">{item.value}%</span>
                      </div>
                    ))}
                  </div>
                </div>
                <div>
                  <p className="text-[10px] text-text-secondary uppercase font-bold tracking-wider mb-1">Balance</p>
                  <p className="font-mono text-lg font-bold">{postureData.performance[postureType].balance}</p>
                </div>
                <div>
                  <p className="text-[10px] text-text-secondary uppercase font-bold tracking-wider mb-1">Core Rotation</p>
                  <p className="font-mono text-lg font-bold text-primary">{postureData.performance[postureType].rotation}</p>
                </div>
                <div>
                  <p className="text-[10px] text-text-secondary uppercase font-bold tracking-wider mb-1">Follow Through</p>
                  <p className="font-mono text-lg font-bold">{postureData.performance[postureType].followThrough}</p>
                </div>
                <div>
                  <p className="text-[10px] text-text-secondary uppercase font-bold tracking-wider mb-1">Knee Bend</p>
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
                        <span className="text-xs text-text-secondary">{item.value}%</span>
                      </div>
                    ))}
                  </div>
                </div>
                <div>
                  <p className="text-[10px] text-text-secondary uppercase font-bold tracking-wider mb-1">Avg Speed</p>
                  <p className="font-mono text-lg font-bold">{reportData.performance.avgSpeed}</p>
                </div>
                <div>
                  <p className="text-[10px] text-text-secondary uppercase font-bold tracking-wider mb-1">Max Speed</p>
                  <p className="font-mono text-lg font-bold text-primary">{reportData.performance.maxSpeed}</p>
                </div>
                <div>
                  <p className="text-[10px] text-text-secondary uppercase font-bold tracking-wider mb-1">Sweet Spot</p>
                  <p className="font-mono text-lg font-bold">{reportData.performance.sweetSpot}</p>
                </div>
                <div>
                  <p className="text-[10px] text-text-secondary uppercase font-bold tracking-wider mb-1">Consistency</p>
                  <p className="font-mono text-lg font-bold">{reportData.performance.consistency}</p>
                </div>
              </>
            )}
          </div>
        </div>
      </StaggerItem>



      {/* Speed Chart */}
      <StaggerItem>
        <div className="bg-white border border-black/10 rounded-[14px] p-5">
          <div className="flex items-center gap-2 mb-6">
            <Activity size={18} className="text-primary" />
            <h3 className="text-sm font-bold uppercase tracking-wider">{isPosture ? 'Stability Over Time' : 'Swing Speed Over Time'}</h3>
          </div>
          <div className="h-[200px] w-full">
            <ResponsiveContainer width="100%" height="100%">
              <AreaChart data={isPosture ? postureData.stabilityData : reportData.speedData} margin={{ top: 10, right: 0, left: -20, bottom: 0 }}>
                <defs>
                  <linearGradient id="colorSpeed" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor={isPosture ? "#22c55e" : "#F27D26"} stopOpacity={0.3}/>
                    <stop offset="95%" stopColor={isPosture ? "#22c55e" : "#F27D26"} stopOpacity={0}/>
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#eee" />
                <XAxis dataKey="time" axisLine={false} tickLine={false} tick={{ fontSize: 10, fill: '#888' }} dy={10} />
                <YAxis axisLine={false} tickLine={false} tick={{ fontSize: 10, fill: '#888' }} />
                <Tooltip 
                  contentStyle={{ borderRadius: '8px', border: 'none', boxShadow: '0 4px 12px rgba(0,0,0,0.1)' }}
                  labelStyle={{ fontWeight: 'bold', color: '#141414', marginBottom: '4px' }}
                />
                <Area type="monotone" dataKey="value" stroke={isPosture ? "#22c55e" : "#F27D26"} strokeWidth={3} fillOpacity={1} fill="url(#colorSpeed)" />
              </AreaChart>
            </ResponsiveContainer>
          </div>
        </div>
      </StaggerItem>

      {/* Physical Condition */}
      <StaggerItem>
        <div className="flex flex-col gap-3">
          <h3 className="text-sm font-bold uppercase tracking-wider text-text-secondary mb-1">Physical Condition</h3>
          
          {/* Heart Rate */}
          <div className="bg-white border border-black/10 rounded-[14px] p-5">
            <div className="flex justify-between items-end mb-6">
              <div>
                <div className="font-display text-5xl font-bold text-primary">142</div>
                <div className="text-[10px] text-text-secondary uppercase font-bold tracking-wider mt-1">Avg Heart Rate (bpm)</div>
              </div>
              <div className="text-right">
                <div className="font-display text-3xl font-bold text-red-500">176</div>
                <div className="text-[10px] text-text-secondary uppercase font-bold tracking-wider mt-1">Peak Heart Rate (bpm)</div>
              </div>
            </div>

            <div className="flex flex-col gap-3 mb-6">
              <div className="flex items-center gap-3 text-xs">
                <div className="w-24 text-text-secondary font-medium">Low Intensity</div>
                <div className="flex-1 h-1.5 bg-black/5 rounded-full overflow-hidden">
                  <div className="h-full bg-stone-400 rounded-full" style={{ width: '10%' }}></div>
                </div>
                <div className="w-8 text-right font-mono">8m</div>
              </div>
              <div className="flex items-center gap-3 text-xs">
                <div className="w-24 text-text-secondary font-medium">Fat Burn</div>
                <div className="flex-1 h-1.5 bg-black/5 rounded-full overflow-hidden">
                  <div className="h-full bg-green-500 rounded-full" style={{ width: '25%' }}></div>
                </div>
                <div className="w-8 text-right font-mono">22m</div>
              </div>
              <div className="flex items-center gap-3 text-xs">
                <div className="w-24 text-text-secondary font-medium">Aerobic</div>
                <div className="flex-1 h-1.5 bg-black/5 rounded-full overflow-hidden">
                  <div className="h-full bg-primary rounded-full" style={{ width: '40%' }}></div>
                </div>
                <div className="w-8 text-right font-mono">31m</div>
              </div>
              <div className="flex items-center gap-3 text-xs">
                <div className="w-24 text-text-secondary font-medium">Sprint</div>
                <div className="flex-1 h-1.5 bg-black/5 rounded-full overflow-hidden">
                  <div className="h-full bg-red-500 rounded-full" style={{ width: '25%' }}></div>
                </div>
                <div className="w-8 text-right font-mono">21m</div>
              </div>
            </div>

            <p className="text-xs text-text-secondary leading-relaxed">
              Spent <span className="font-bold text-black">31 minutes</span> in the aerobic zone — the golden zone for improving endurance.
            </p>
          </div>

          {/* Calories & Training Volume */}
          <div className="grid grid-cols-2 gap-3">
            <div className="bg-white border border-black/10 rounded-[14px] p-5 flex flex-col justify-between">
              <div>
                <div className="text-[10px] text-text-secondary uppercase font-bold tracking-wider mb-2">Calories Burned</div>
                <div className="font-display text-4xl font-bold mb-1">614</div>
                <div className="text-xs text-text-secondary">kcal</div>
              </div>
              <div className="mt-6">
                <div className="text-[10px] text-text-secondary uppercase font-bold tracking-wider mb-1">Equivalent to jogging</div>
                <div className="text-lg font-bold text-green-600">~52 mins</div>
              </div>
            </div>
            
            <div className="bg-white border border-black/10 rounded-[14px] p-5 flex flex-col justify-between">
              <div>
                <div className="text-[10px] text-text-secondary uppercase font-bold tracking-wider mb-2">Recent Volume</div>
                <div className="h-[60px] w-full mt-2">
                  <ResponsiveContainer width="100%" height="100%">
                    <LineChart data={[{v: 30}, {v: 45}, {v: 50}, {v: 70}]}>
                      <Line type="monotone" dataKey="v" stroke="#F27D26" strokeWidth={2} dot={{r: 3, fill: '#F27D26', strokeWidth: 0}} />
                    </LineChart>
                  </ResponsiveContainer>
                </div>
                <div className="text-[10px] text-text-secondary mt-2">mins / session</div>
              </div>
              <div className="mt-2 flex items-center gap-1 text-green-600">
                <TrendingUp size={14} />
                <span className="text-sm font-bold">Steady Growth</span>
              </div>
            </div>
          </div>

          {/* Recovery Suggestions */}
          <div className="bg-white border border-black/10 rounded-[14px] p-5">
            <h4 className="text-[10px] text-text-secondary uppercase font-bold tracking-wider mb-4">Recovery Suggestions</h4>
            <ul className="flex flex-col gap-3">
              <li className="flex gap-3 items-start">
                <div className="w-4 h-4 rounded-full border-2 border-primary/30 flex items-center justify-center shrink-0 mt-0.5">
                  <div className="w-1.5 h-1.5 rounded-full bg-primary"></div>
                </div>
                <span className="text-sm">Hydrate 600-800ml within 30 mins after exercise</span>
              </li>
              <li className="flex gap-3 items-start">
                <div className="w-4 h-4 rounded-full border-2 border-primary/30 flex items-center justify-center shrink-0 mt-0.5">
                  <div className="w-1.5 h-1.5 rounded-full bg-primary"></div>
                </div>
                <span className="text-sm">Stretch for 10 mins, focusing on hamstrings and shoulders</span>
              </li>
              <li className="flex gap-3 items-start">
                <div className="w-4 h-4 rounded-full border-2 border-primary/30 flex items-center justify-center shrink-0 mt-0.5">
                  <div className="w-1.5 h-1.5 rounded-full bg-primary"></div>
                </div>
                <span className="text-sm">Next session recommended interval ≥ 24 hours</span>
              </li>
            </ul>
          </div>
        </div>
      </StaggerItem>

      {/* Session Insights */}
      <StaggerItem>
        <div className="flex flex-col gap-3">
          <h3 className="text-sm font-bold uppercase tracking-wider text-text-secondary mb-1">Session Insights</h3>
          {data.insights.map((insight, index) => (
            <div key={index} className="border border-black/10 rounded-[14px] p-4 bg-white flex gap-4 items-start">
              <div className={`w-10 h-10 rounded-full ${insight.bgColor} flex items-center justify-center shrink-0`}>
                {insight.icon}
              </div>
              <div>
                <h4 className="font-bold text-sm mb-1">{insight.title}</h4>
                <p className="text-xs text-text-secondary leading-relaxed">{insight.description}</p>
              </div>
            </div>
          ))}
        </div>
      </StaggerItem>

    </PageTransition>
  );
}
