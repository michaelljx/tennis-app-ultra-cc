import { simulateNetwork, isMockMode } from './_helpers';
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
  if (isMockMode()) return simulateNetwork(mockEvents);

  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();

  const { data } = await supabase
    .from('events')
    .select('*, users!inner(name, avatar)')
    .eq('status', 'Active')
    .order('created_at', { ascending: false });

  if (!data) return [];

  type EventWithOrganizer = {
    id: number;
    title: string;
    location: string;
    time: string;
    level: string;
    spots: string;
    match_score: number;
    type: TennisEvent['type'];
    distance: number;
    created_at: string;
    users: { name: string; avatar: string } | { name: string; avatar: string }[];
  };

  return (data as unknown as EventWithOrganizer[]).map((event) => {
    const organizer = Array.isArray(event.users) ? event.users[0] : event.users;
    return {
      id: event.id,
      title: event.title,
      location: event.location,
      time: event.time,
      level: event.level,
      spots: event.spots,
      organizer: {
        name: organizer.name,
        avatar: organizer.avatar,
      },
      matchScore: event.match_score,
      type: event.type,
      distance: event.distance,
      timestamp: new Date(event.created_at).getTime(),
    };
  });
}

export async function getMyInitiatedEvents(): Promise<MyEvent[]> {
  if (isMockMode()) return simulateNetwork(mockInitiatedEvents);

  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();

  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return [];

  const { data } = await supabase
    .from('events')
    .select('id, title, status, time, spots')
    .eq('organizer_id', user.id)
    .order('created_at', { ascending: false });

  if (!data) return [];

  type EventRow = { id: number; title: string; status: string; time: string; spots: string };

  return (data as unknown as EventRow[]).map((event) => ({
    id: event.id,
    title: event.title,
    status: event.status as MyEvent['status'],
    time: event.time,
    participants: event.spots,
  }));
}

export async function getMyJoinedEvents(): Promise<MyEvent[]> {
  if (isMockMode()) return simulateNetwork(mockJoinedEvents);

  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();

  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return [];

  const { data } = await supabase
    .from('event_participants')
    .select('events!inner(id, title, status, time, organizer_id, users!inner(name))')
    .eq('user_id', user.id);

  if (!data) return [];

  type ParticipantWithEvent = {
    events: {
      id: number;
      title: string;
      status: string;
      time: string;
      users: { name: string } | { name: string }[];
    };
  };

  return (data as unknown as ParticipantWithEvent[]).map((participant) => {
    const event = participant.events;
    const organizer = Array.isArray(event.users) ? event.users[0] : event.users;
    return {
      id: event.id,
      title: event.title,
      status: event.status as MyEvent['status'],
      time: event.time,
      organizer: organizer.name,
    };
  });
}

export async function createEvent(data: CreateEventFormData): Promise<MyEvent> {
  if (isMockMode()) {
    const newEvent: MyEvent = {
      id: Date.now(),
      title: data.title,
      status: 'Active',
      time: data.date && data.time ? `${data.date} ${data.time}` : 'Just now',
      participants: `1/${data.spots || '2'}`,
    };
    return simulateNetwork(newEvent, { minMs: 400, maxMs: 800 });
  }

  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();

  const { data: { user } } = await supabase.auth.getUser();
  if (!user) throw new Error('Not authenticated');

  const { data: newEvent, error } = await supabase
    .from('events')
    .insert({
      title: data.title,
      type: data.type as 'SINGLE' | 'DOUBLES' | 'TRAINING',
      location: data.location,
      time: `${data.date} ${data.time}`,
      level: data.level,
      spots: `1/${data.spots || '2'}`,
      organizer_id: user.id,
      distance: 0,
      status: 'Active',
      description: data.description,
    })
    .select()
    .single();

  if (error || !newEvent) throw new Error(error?.message ?? 'Failed to create event');

  return {
    id: newEvent.id,
    title: newEvent.title,
    status: newEvent.status,
    time: newEvent.time,
    participants: newEvent.spots,
  };
}

export async function joinEvent(eventId: number): Promise<void> {
  if (isMockMode()) return simulateNetwork(undefined);

  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();

  const { data: { user } } = await supabase.auth.getUser();
  if (!user) throw new Error('Not authenticated');

  await supabase
    .from('event_participants')
    .insert({ event_id: eventId, user_id: user.id });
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
