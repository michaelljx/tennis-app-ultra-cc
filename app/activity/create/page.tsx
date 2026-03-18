'use client';

import { useState } from 'react';
import { useRouter } from 'next/navigation';
import { ChevronLeft, MapPin, Calendar, Clock, Users, AlignLeft } from 'lucide-react';
import { PageTransition, StaggerItem } from '@/components/PageTransition';
import { createEvent } from '@/lib/services/events';

export default function CreateEventPage() {
  const router = useRouter();
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [formData, setFormData] = useState({
    title: '',
    type: 'SINGLE',
    location: '',
    date: '',
    time: '',
    level: '3.0',
    spots: '2',
    description: ''
  });

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setIsSubmitting(true);

    try {
      await createEvent(formData);

      const params = new URLSearchParams({
        showMyEvents: 'true',
        newTitle: formData.title,
        newTime: formData.date && formData.time ? `${formData.date} ${formData.time}` : 'Just now',
        newSpots: formData.spots
      });

      router.push(`/activity?${params.toString()}`);
    } catch (err) {
      console.error('Failed to create event:', err);
      setIsSubmitting(false);
    }
  };

  return (
    <div className="flex flex-col min-h-screen pb-24 md:pb-8">
      {/* Header */}
      <header className="sticky top-0 z-50 flex items-center gap-4 p-4 border-b border-contrast/5 bg-base/80 backdrop-blur-md">
        <button
          onClick={() => router.back()}
          className="p-2 hover:bg-contrast/5 rounded-full transition-colors"
        >
          <ChevronLeft size={24} />
        </button>
        <h1 className="text-xl font-bold uppercase tracking-tight">Create Event</h1>
      </header>

      <PageTransition className="flex-1 p-6 space-y-8 overflow-y-auto">
        <form onSubmit={handleSubmit} className="space-y-8">
          {/* Basic Info */}
          <StaggerItem>
            <section className="space-y-4">
              <div className="space-y-2">
                <label className="text-[10px] font-bold uppercase tracking-widest text-secondary">Event Title</label>
                <input
                  type="text"
                  required
                  placeholder="e.g. Weekend Friendly Match"
                  className="w-full p-4 bg-surface border border-contrast/5 rounded-[16px] focus:outline-none focus:border-accent transition-colors font-medium text-contrast"
                  value={formData.title}
                  onChange={(e) => setFormData({...formData, title: e.target.value})}
                />
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div className="space-y-2">
                  <label className="text-[10px] font-bold uppercase tracking-widest text-secondary">Match Type</label>
                  <select
                    className="w-full p-4 bg-surface border border-contrast/5 rounded-[16px] focus:outline-none focus:border-accent transition-colors font-medium appearance-none text-contrast"
                    value={formData.type}
                    onChange={(e) => setFormData({...formData, type: e.target.value})}
                  >
                    <option value="SINGLE">Singles</option>
                    <option value="DOUBLES">Doubles</option>
                    <option value="TRAINING">Training</option>
                  </select>
                </div>
                <div className="space-y-2">
                  <label className="text-[10px] font-bold uppercase tracking-widest text-secondary">NTRP Level</label>
                  <select
                    className="w-full p-4 bg-surface border border-contrast/5 rounded-[16px] focus:outline-none focus:border-accent transition-colors font-medium appearance-none text-contrast"
                    value={formData.level}
                    onChange={(e) => setFormData({...formData, level: e.target.value})}
                  >
                    <option value="2.0">2.0 (Beginner)</option>
                    <option value="2.5">2.5</option>
                    <option value="3.0">3.0 (Intermediate)</option>
                    <option value="3.5">3.5</option>
                    <option value="4.0">4.0 (Advanced)</option>
                    <option value="4.5">4.5+</option>
                  </select>
                </div>
              </div>
            </section>
          </StaggerItem>

          {/* Location & Time */}
          <StaggerItem>
            <section className="space-y-4">
              <div className="space-y-2">
                <label className="text-[10px] font-bold uppercase tracking-widest text-secondary flex items-center gap-1">
                  <MapPin size={12} /> Location
                </label>
                <input
                  type="text"
                  required
                  placeholder="Search court or enter address"
                  className="w-full p-4 bg-surface border border-contrast/5 rounded-[16px] focus:outline-none focus:border-accent transition-colors font-medium text-contrast"
                  value={formData.location}
                  onChange={(e) => setFormData({...formData, location: e.target.value})}
                />
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div className="space-y-2">
                  <label className="text-[10px] font-bold uppercase tracking-widest text-secondary flex items-center gap-1">
                    <Calendar size={12} /> Date
                  </label>
                  <input
                    type="date"
                    required
                    className="w-full p-4 bg-surface border border-contrast/5 rounded-[16px] focus:outline-none focus:border-accent transition-colors font-medium text-contrast"
                    value={formData.date}
                    onChange={(e) => setFormData({...formData, date: e.target.value})}
                  />
                </div>
                <div className="space-y-2">
                  <label className="text-[10px] font-bold uppercase tracking-widest text-secondary flex items-center gap-1">
                    <Clock size={12} /> Time
                  </label>
                  <input
                    type="time"
                    required
                    className="w-full p-4 bg-surface border border-contrast/5 rounded-[16px] focus:outline-none focus:border-accent transition-colors font-medium text-contrast"
                    value={formData.time}
                    onChange={(e) => setFormData({...formData, time: e.target.value})}
                  />
                </div>
              </div>
            </section>
          </StaggerItem>

          {/* Details */}
          <StaggerItem>
            <section className="space-y-4">
              <div className="space-y-2">
                <label className="text-[10px] font-bold uppercase tracking-widest text-secondary flex items-center gap-1">
                  <Users size={12} /> Total Spots
                </label>
                <div className="flex items-center gap-4">
                  <input
                    type="range"
                    min="1"
                    max="8"
                    className="flex-1 accent-accent"
                    value={formData.spots}
                    onChange={(e) => setFormData({...formData, spots: e.target.value})}
                  />
                  <span className="w-12 text-center font-bold text-lg">{formData.spots}</span>
                </div>
              </div>

              <div className="space-y-2">
                <label className="text-[10px] font-bold uppercase tracking-widest text-secondary flex items-center gap-1">
                  <AlignLeft size={12} /> Description
                </label>
                <textarea
                  rows={4}
                  placeholder="Tell others about the match rules, court fees, etc."
                  className="w-full p-4 bg-surface border border-contrast/5 rounded-[16px] focus:outline-none focus:border-accent transition-colors font-medium resize-none text-contrast"
                  value={formData.description}
                  onChange={(e) => setFormData({...formData, description: e.target.value})}
                />
              </div>
            </section>
          </StaggerItem>

          {/* Submit Button */}
          <StaggerItem>
            <div className="fixed bottom-24 md:bottom-0 left-1/2 -translate-x-1/2 w-full max-w-md md:max-w-2xl p-6 bg-base/80 backdrop-blur-md border-t border-contrast/5 z-40">
              <button
                type="submit"
                disabled={isSubmitting}
                className="w-full bg-accent text-base font-bold uppercase tracking-widest py-4 rounded-[20px] hover:bg-accent/80 transition-colors shadow-lg shadow-accent/10 disabled:opacity-50"
              >
                {isSubmitting ? 'Creating...' : 'Publish Event'}
              </button>
            </div>
          </StaggerItem>
        </form>
      </PageTransition>
    </div>
  );
}
