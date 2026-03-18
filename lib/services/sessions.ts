import { simulateNetwork, isMockMode } from './_helpers';
import type {
  WeeklyOverview,
  SessionCardData,
  AIInsight,
  DataRangeConfig,
  DataRange,
  TrainingReport,
  PostureReport,
} from '@/types';

const mockWeeklyOverview: WeeklyOverview = {
  totalSwings: 1240,
  percentileBeat: 85,
  duration: '8.5h',
  distance: '4.2km',
  calories: '2,450',
};

const mockRecentSessions: SessionCardData[] = [
  { date: 'Today', type: 'Training', duration: '1h 30m', score: 85, image: 'https://picsum.photos/seed/session1/200/200' },
  { id: 'posture', date: 'Today', type: 'Posture Analysis', duration: '45m', score: 92, image: 'https://picsum.photos/seed/posture/200/200' },
  { date: 'Yesterday', type: 'Match', duration: '2h 15m', score: 78, image: 'https://picsum.photos/seed/session2/200/200' },
];

const mockAIInsights: AIInsight[] = [
  {
    id: 'insight-1',
    title: 'Forehand Topspin Improved',
    description: 'Your average RPM increased by 12% compared to last month. Keep focusing on the low-to-high racket path.',
    improvementPercent: 12,
  },
  {
    id: 'insight-2',
    title: 'Serve Toss Inconsistency',
    description: 'Detected varying toss heights in your last session. Try the "wall toss" drill to build muscle memory.',
    improvementPercent: -5,
  },
];

const mockDataByRange: Record<DataRange, DataRangeConfig> = {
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
      over5ShotsDate: 'Oct 12',
    },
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
      over5ShotsDate: 'Oct 18',
    },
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
      over5ShotsDate: 'Mar 05',
    },
  },
};

const mockTrainingReport: TrainingReport = {
  date: 'Today, 10:00 AM',
  location: 'Central Park Tennis Club',
  type: 'Training Session',
  score: 85,
  metrics: { duration: '1h 30m', swings: 450, calories: '850 kcal', distance: '2.1 km' },
  performance: { avgSpeed: '110 km/h', maxSpeed: '165 km/h', sweetSpot: '72%', consistency: '88%' },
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
      iconType: 'zap',
      bgColor: 'bg-accent/10',
    },
    {
      title: 'Consistent Sweet Spot',
      description: 'You hit the sweet spot on 72% of your shots, showing great focus and timing.',
      iconType: 'target',
      bgColor: 'bg-green-400/10',
    },
  ],
};

const mockPostureReport: PostureReport = {
  date: 'Today, 14:00 PM',
  location: 'Central Park Tennis Club',
  type: 'Posture Analysis',
  score: 92,
  metrics: { duration: '45m', swings: 120, calories: '320 kcal', distance: '0.5 km' },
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
    },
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
      iconType: 'trending-up',
      bgColor: 'bg-green-400/10',
    },
    {
      title: 'Improve Knee Bend on Serves',
      description: 'Your knee bend on serves was slightly shallow. Focus on dropping your hips more for explosive power.',
      iconType: 'activity',
      bgColor: 'bg-red-400/10',
    },
  ],
};

export async function getWeeklyOverview(): Promise<WeeklyOverview> {
  if (isMockMode()) return simulateNetwork(mockWeeklyOverview);

  // Uses browser client (compatible with both RSC and client components)
  // Note: data/this-week and data/report/[id] remain use client and import this module
  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return mockWeeklyOverview;

  const now = new Date();
  const weekStart = new Date(now);
  weekStart.setDate(now.getDate() - now.getDay());

  const { data } = await supabase
    .from('training_sessions')
    .select('duration, session_metrics(swings, calories, distance)')
    .eq('user_id', user.id)
    .gte('date', weekStart.toISOString().split('T')[0]);

  if (!data || data.length === 0) return mockWeeklyOverview;

  type SessionRow = {
    duration: string;
    session_metrics: { swings: number; calories: number; distance: number }[];
  };
  const rows = data as unknown as SessionRow[];
  const totalSwings = rows.reduce((sum, s) => sum + (s.session_metrics?.[0]?.swings ?? 0), 0);
  const totalCalories = rows.reduce((sum, s) => sum + (s.session_metrics?.[0]?.calories ?? 0), 0);
  const totalDistance = rows.reduce((sum, s) => sum + (s.session_metrics?.[0]?.distance ?? 0), 0);

  return {
    totalSwings,
    percentileBeat: 75,
    duration: `${rows.length}h`,
    distance: `${totalDistance.toFixed(1)}km`,
    calories: totalCalories.toLocaleString(),
  };
}

export async function getRecentSessions(): Promise<SessionCardData[]> {
  if (isMockMode()) return simulateNetwork(mockRecentSessions);

  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return mockRecentSessions;

  const { data } = await supabase
    .from('training_sessions')
    .select('id, date, type, duration, score, image')
    .eq('user_id', user.id)
    .order('date', { ascending: false })
    .limit(3);

  if (!data) return [];

  type SessionRow = { id: string; date: string; type: string; duration: string; score: number; image: string };
  return (data as unknown as SessionRow[]).map((s) => ({
    id: s.id,
    date: s.date,
    type: s.type,
    duration: s.duration,
    score: s.score,
    image: s.image,
  }));
}

export async function getAIInsights(): Promise<AIInsight[]> {
  if (isMockMode()) return simulateNetwork(mockAIInsights);
  // AI insights remain mock until Gemini integration (Phase 3.6)
  return mockAIInsights;
}

export async function getDataByRange(range: DataRange): Promise<DataRangeConfig> {
  if (isMockMode()) return simulateNetwork(mockDataByRange[range]);
  // Complex aggregation — mock until real analytics pipeline is built
  return mockDataByRange[range];
}

export async function getTrainingReport(_id: string): Promise<TrainingReport> {
  if (isMockMode()) return simulateNetwork(mockTrainingReport);

  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();

  const { data } = await supabase
    .from('training_sessions')
    .select('*, session_metrics(*)')
    .eq('id', _id)
    .single();

  // Full TrainingReport mapping from DB — placeholder until report schema is finalized
  if (!data) return mockTrainingReport;
  return mockTrainingReport;
}

export async function getPostureReport(_id: string): Promise<PostureReport> {
  if (isMockMode()) return simulateNetwork(mockPostureReport);

  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();

  const { data } = await supabase
    .from('training_sessions')
    .select('*, session_metrics(*)')
    .eq('id', _id)
    .single();

  // Full PostureReport mapping from DB — placeholder until report schema is finalized
  if (!data) return mockPostureReport;
  return mockPostureReport;
}
