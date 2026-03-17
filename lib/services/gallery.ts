import { simulateNetwork } from './_helpers';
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
  return simulateNetwork(mockVideoGallery);
}

export async function getPicGallery(): Promise<GalleryPicGroup[]> {
  return simulateNetwork(mockPicGallery);
}
