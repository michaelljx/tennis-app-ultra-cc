import { simulateNetwork, isMockMode } from './_helpers';
import type { GalleryVideoGroup, GalleryPicGroup } from '@/types';

const mockVideoGallery: GalleryVideoGroup[] = [
  {
    date: 'Today, Mar 15',
    videos: [
      {
        id: '1',
        time: '09:30 AM',
        totalClips: 12,
        longestRally: 24,
        over5Rallies: 3,
        perfectSwings: 5,
        thumbnail: 'https://picsum.photos/seed/tennis1/400/300',
      },
      {
        id: '2',
        time: '08:15 AM',
        totalClips: 8,
        longestRally: 15,
        over5Rallies: 1,
        perfectSwings: 2,
        thumbnail: 'https://picsum.photos/seed/tennis2/400/300',
      },
    ],
  },
  {
    date: 'Yesterday, Mar 14',
    videos: [
      {
        id: '3',
        time: '04:20 PM',
        totalClips: 25,
        longestRally: 32,
        over5Rallies: 8,
        perfectSwings: 12,
        thumbnail: 'https://picsum.photos/seed/tennis3/400/300',
      },
    ],
  },
];

const mockPicGallery: GalleryPicGroup[] = [
  {
    date: 'Today, Mar 15',
    pics: [
      { id: 'p1', time: '09:45 AM', title: 'Perfect Forehand', thumbnail: 'https://picsum.photos/seed/tennis4/400/300' },
      { id: 'p2', time: '08:30 AM', title: 'Serve Toss', thumbnail: 'https://picsum.photos/seed/tennis5/400/300' },
    ],
  },
  {
    date: 'Yesterday, Mar 14',
    pics: [
      { id: 'p3', time: '04:50 PM', title: 'Backhand Slice', thumbnail: 'https://picsum.photos/seed/tennis6/400/300' },
    ],
  },
];

export async function getVideoGallery(): Promise<GalleryVideoGroup[]> {
  if (isMockMode()) return simulateNetwork(mockVideoGallery);

  // Uses browser client; will switch to server client after Phase 3C RSC conversion
  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return mockVideoGallery;

  const { data } = await supabase
    .from('media_sessions')
    .select('id, date, type, media_clips(*)')
    .eq('user_id', user.id)
    .eq('type', 'video')
    .order('date', { ascending: false });

  if (!data || data.length === 0) return mockVideoGallery;
  // Full mapping deferred until media table schema is finalized
  return mockVideoGallery;
}

export async function getPicGallery(): Promise<GalleryPicGroup[]> {
  if (isMockMode()) return simulateNetwork(mockPicGallery);

  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return mockPicGallery;

  const { data } = await supabase
    .from('media_sessions')
    .select('id, date, type, media_photos(*)')
    .eq('user_id', user.id)
    .eq('type', 'photo')
    .order('date', { ascending: false });

  if (!data || data.length === 0) return mockPicGallery;
  // Full mapping deferred until media table schema is finalized
  return mockPicGallery;
}
