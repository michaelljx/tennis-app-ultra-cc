import { simulateNetwork } from './_helpers';
import type { FeedPost } from '@/types';

const mockFollowingFeed: FeedPost[] = [
  {
    user: { name: 'Alex Chen', level: '4.5', avatar: 'https://picsum.photos/seed/alex/100/100' },
    content: 'Great session today! Working on my backhand slice. The AI coach suggested keeping the racket face slightly more open on contact.',
    image: 'https://picsum.photos/seed/tennis1/600/400',
    likes: 124,
    comments: 12,
    time: '2h ago',
  },
  {
    user: { name: 'Sarah Lin', level: '3.0', avatar: 'https://picsum.photos/seed/sarah/100/100' },
    content: 'First time trying the new drills. Legs are burning but it feels good!',
    image: 'https://picsum.photos/seed/tennis2/600/400',
    likes: 89,
    comments: 5,
    time: '5h ago',
  },
];

const mockForYouFeed: FeedPost[] = [
  {
    user: { name: 'Mike Johnson', level: '5.0', avatar: 'https://picsum.photos/seed/mike/100/100' },
    content: 'Check out this serve analysis. AI detected a slight hitch in the trophy position. Fixed it and gained 5mph!',
    image: 'https://picsum.photos/seed/tennis3/600/400',
    likes: 256,
    comments: 18,
    time: '1h ago',
  },
  {
    user: { name: 'Elena Rodriguez', level: '4.0', avatar: 'https://picsum.photos/seed/elena/100/100' },
    content: 'Match day! AI predicted a 65% win probability based on my recent form. Let\'s see if it\'s right.',
    image: 'https://picsum.photos/seed/tennis4/600/400',
    likes: 142,
    comments: 24,
    time: '3h ago',
  },
];

export async function getFollowingFeed(): Promise<FeedPost[]> {
  return simulateNetwork(mockFollowingFeed);
}

export async function getForYouFeed(): Promise<FeedPost[]> {
  return simulateNetwork(mockForYouFeed);
}

export async function getAIHighlight(): Promise<{ greeting: string; insightText: string }> {
  return simulateNetwork({
    greeting: 'Michael',
    insightText: 'Your AI analysis shows a 15% improvement in toss consistency.',
  });
}
