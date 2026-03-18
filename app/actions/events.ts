'use server';

import { revalidatePath } from 'next/cache';
import { createEvent, joinEvent } from '@/lib/services/events';
import type { CreateEventFormData } from '@/types';

export async function createEventAction(formData: FormData) {
  const data: CreateEventFormData = {
    title: formData.get('title') as string,
    type: formData.get('type') as string,
    location: formData.get('location') as string,
    date: formData.get('date') as string,
    time: formData.get('time') as string,
    level: formData.get('level') as string,
    spots: formData.get('spots') as string,
    description: formData.get('description') as string,
  };

  const newEvent = await createEvent(data);
  revalidatePath('/activity');
  return newEvent;
}

export async function joinEventAction(eventId: number) {
  await joinEvent(eventId);
  revalidatePath('/activity');
}
