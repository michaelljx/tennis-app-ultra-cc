'use client';

import { useState } from 'react';
import { ArrowLeft, Calendar, PieChart, Activity, Repeat, PlayCircle, TrendingUp, MapPin } from 'lucide-react';
import Link from 'next/link';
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
  const currentData = dataByRange[range];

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
          <select 
            value={range}
            onChange={(e) => setRange(e.target.value as DataRange)}
            className="bg-contrast/5 border-none rounded-lg px-3 py-1.5 text-sm font-medium outline-none focus:ring-2 focus:ring-accent/50 text-contrast"
          >
            <option value="week">Week</option>
            <option value="month">Month</option>
            <option value="year">Year</option>
          </select>
        </header>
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
          <div className="h-[200px] w-full">
            <ResponsiveContainer width="100%" height="100%">
              <ComposedChart data={currentData.chartData} margin={{ top: 0, right: 0, left: -20, bottom: 0 }}>
                <XAxis dataKey="day" axisLine={false} tickLine={false} tick={{ fontSize: 12, fill: '#A09488' }} />
                <YAxis yAxisId="left" axisLine={false} tickLine={false} tick={{ fontSize: 12, fill: '#A09488' }} />
                <YAxis yAxisId="right" orientation="right" axisLine={false} tickLine={false} tick={{ fontSize: 12, fill: '#A09488' }} tickFormatter={(val) => `${val}%`} />
                <Tooltip 
                  cursor={{ fill: '#ffffff10' }}
                  contentStyle={{ borderRadius: '8px', border: '1px solid rgba(255,255,255,0.05)', backgroundColor: '#201C18', color: '#F2EDE4', boxShadow: '0 4px 12px rgba(0,0,0,0.5)' }}
                  formatter={(value: any, name: any) => {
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
                <button className="text-accent hover:text-accent/80 transition-colors">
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
                <button className="text-accent hover:text-accent/80 transition-colors">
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
                <button className="text-accent hover:text-accent/80 transition-colors">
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
          <div className="h-[200px] w-full">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={currentData.chartData} margin={{ top: 5, right: 0, left: -20, bottom: 0 }}>
                <XAxis dataKey="day" axisLine={false} tickLine={false} tick={{ fontSize: 12, fill: '#A09488' }} />
                <YAxis axisLine={false} tickLine={false} tick={{ fontSize: 12, fill: '#A09488' }} domain={[0, 100]} tickFormatter={(val) => `${val}%`} />
                <Tooltip 
                  contentStyle={{ borderRadius: '8px', border: '1px solid rgba(255,255,255,0.05)', backgroundColor: '#201C18', color: '#F2EDE4', boxShadow: '0 4px 12px rgba(0,0,0,0.5)' }}
                  formatter={(value: any, name: any) => {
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

    </PageTransition>
  );
}
