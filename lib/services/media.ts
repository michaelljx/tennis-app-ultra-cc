import { simulateNetwork, isMockMode } from './_helpers';
import type { MediaSession } from '@/types';

const mockMediaSessions: MediaSession[] = [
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
      shots: 183,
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
        comments: 0,
      },
      { id: 'h1', title: 'AI Highlights', subtitle: 'RALLY BY RALLY', count: '10 RALLIES', thumbnail: 'https://picsum.photos/seed/tennis2/400/225', icon: '🧠' },
      { id: 'h2', title: '5 Most Tiring Rallies', subtitle: 'RALLY BY RALLY', count: '5 RALLIES', thumbnail: 'https://picsum.photos/seed/tennis3/400/225' },
      { id: 'h3', title: '5 Longest Rallies', subtitle: 'RALLY BY RALLY', count: '5 RALLIES', thumbnail: 'https://picsum.photos/seed/tennis4/400/225' },
    ],
    photos: [
      { id: 'p1', url: 'https://picsum.photos/seed/photo1/400/400' },
      { id: 'p2', url: 'https://picsum.photos/seed/photo2/400/400' },
      { id: 'p3', url: 'https://picsum.photos/seed/photo3/400/400' },
      { id: 'p4', url: 'https://picsum.photos/seed/photo4/400/400' },
      { id: 'p5', url: 'https://picsum.photos/seed/photo5/400/400' },
      { id: 'p6', url: 'https://picsum.photos/seed/photo6/400/400' },
      { id: 'p7', url: 'https://picsum.photos/seed/photo7/400/400' },
      { id: 'p8', url: 'https://picsum.photos/seed/photo8/400/400' },
      { id: 'p9', url: 'https://picsum.photos/seed/photo9/400/400' },
      { id: 'p10', url: 'https://picsum.photos/seed/photo10/400/400' },
      { id: 'p11', url: 'https://picsum.photos/seed/photo11/400/400' },
    ],
  },
];

export async function getMediaSessions(): Promise<MediaSession[]> {
  if (isMockMode()) return simulateNetwork(mockMediaSessions);

  // Uses server client — called from RSC in Phase 3C
  // Uses browser client — profile/page.tsx (use client) also imports this module
  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return mockMediaSessions;

  const { data } = await supabase
    .from('media_sessions')
    .select('*, media_clips(*), media_photos(*)')
    .eq('user_id', user.id)
    .order('date', { ascending: false });

  if (!data || data.length === 0) return mockMediaSessions;
  // Full mapping deferred until media table schema is finalized
  return mockMediaSessions;
}

export async function getMediaVideoUrl(sessionId: string, clipId: string): Promise<string> {
  if (isMockMode()) return simulateNetwork('https://www.w3schools.com/html/mov_bbb.mp4');

  // Uses browser client — profile/page.tsx (use client) also imports this module
  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();

  const { data } = await supabase
    .from('media_clips')
    .select('thumbnail')
    .eq('id', clipId)
    .single();

  if (!data) return 'https://www.w3schools.com/html/mov_bbb.mp4';

  // In real mode, return a Supabase Storage public URL
  const { data: { publicUrl } } = supabase.storage
    .from('media')
    .getPublicUrl(`sessions/${sessionId}/clips/${clipId}.mp4`);

  return publicUrl || 'https://www.w3schools.com/html/mov_bbb.mp4';
}
