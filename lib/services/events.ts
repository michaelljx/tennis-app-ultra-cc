import { simulateNetwork } from './_helpers';
import type { TennisEvent, MyEvent, SortOptionConfig, CreateEventFormData } from '@/types';

const mockEvents: TennisEvent[] = [
  {
    id: 1,
    title: 'Weekend Mixed Doubles',
    location: 'Chaoyang Tennis Center',
    time: 'Sat, 3:00 PM',
    level: 'NTRP 3.0-4.0',
    spots: '2/4',
    organizer: { name: 'David W.', avatar: 'https://picsum.photos/seed/david/100/100' },
    matchScore: 95,
    type: 'DOUBLES',
    distance: 2.5,
    timestamp: new Date().getTime() + 86400000,
  },
  {
    id: 2,
    title: 'Morning Drill Session',
    location: 'Olympic Forest Park',
    time: 'Sun, 8:00 AM',
    level: 'NTRP 4.0+',
    spots: '1/2',
    organizer: { name: 'Coach Li', avatar: 'https://picsum.photos/seed/li/100/100' },
    matchScore: 88,
    type: 'SINGLE',
    distance: 5.2,
    timestamp: new Date().getTime() + 172800000,
  },
  {
    id: 3,
    title: 'Advanced Singles Match',
    location: 'Workers Stadium',
    time: 'Today, 6:00 PM',
    level: 'NTRP 4.5+',
    spots: '0/2',
    organizer: { name: 'Sarah J.', avatar: 'https://picsum.photos/seed/sarah/100/100' },
    matchScore: 92,
    type: 'SINGLE',
    distance: 1.2,
    timestamp: new Date().getTime() + 3600000,
  },
];

const mockInitiatedEvents: MyEvent[] = [
  { id: 101, title: 'Sunday Morning Rally', status: 'Active', time: 'Sun, 9:00 AM', participants: '3/4' },
  { id: 102, title: 'Advanced Drill Session', status: 'Completed', time: 'Last Wed', participants: '2/2' },
];

const mockJoinedEvents: MyEvent[] = [
  { id: 201, title: 'Weekend Mixed Doubles', status: 'Confirmed', time: 'Sat, 3:00 PM', organizer: 'David W.' },
  { id: 202, title: 'Evening Singles Match', status: 'Pending', time: 'Mon, 7:00 PM', organizer: 'Mike R.' },
];

export async function getEvents(): Promise<TennisEvent[]> {
  return simulateNetwork(mockEvents);
}

export async function getMyInitiatedEvents(): Promise<MyEvent[]> {
  return simulateNetwork(mockInitiatedEvents);
}

export async function getMyJoinedEvents(): Promise<MyEvent[]> {
  return simulateNetwork(mockJoinedEvents);
}

export async function createEvent(data: CreateEventFormData): Promise<MyEvent> {
  const newEvent: MyEvent = {
    id: Date.now(),
    title: data.title,
    status: 'Active',
    time: data.date && data.time ? `${data.date} ${data.time}` : 'Just now',
    participants: `1/${data.spots || '2'}`,
  };
  return simulateNetwork(newEvent, { minMs: 400, maxMs: 800 });
}

export async function joinEvent(eventId: number): Promise<void> {
  return simulateNetwork(undefined);
}

export function getSortOptions(): SortOptionConfig[] {
  return [
    { id: 'FOR_YOU', label: 'For You' },
    { id: 'NEARBY', label: 'Nearby' },
    { id: 'THIS_WEEK', label: 'This Week' },
  ];
}

export function getTypeOptions(): string[] {
  return ['ALL', 'SINGLE', 'DOUBLES'];
}
