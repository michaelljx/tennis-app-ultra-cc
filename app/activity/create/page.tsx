'use client';

import { useState } from 'react';
import { useRouter } from 'next/navigation';
import { ChevronLeft, MapPin, Calendar, Clock, Users, Trophy, AlignLeft } from 'lucide-react';
import { PageTransition, StaggerItem } from '@/components/PageTransition';

export default function CreateEventPage() {
  const router = useRouter();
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

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    // In a real app, we would save this to a database
    console.log('Event Created:', formData);
    
    // Pass query parameters to trigger the My Events modal and add the new event
    const params = new URLSearchParams({
      showMyEvents: 'true',
      newTitle: formData.title,
      newTime: formData.date && formData.time ? `${formData.date} ${formData.time}` : 'Just now',
      newSpots: formData.spots
    });
    
    router.push(`/activity?${params.toString()}`);
  };

  return (
    <div className="flex flex-col min-h-screen bg-white pt-[73px]">
      {/* Header */}
      <header className="fixed top-0 w-full max-w-md z-50 flex items-center gap-4 p-4 border-b border-black/5 bg-white/80 backdrop-blur-md">
        <button 
          onClick={() => router.back()}
          className="p-2 hover:bg-gray-100 rounded-full transition-colors"
        >
          <ChevronLeft size={24} />
        </button>
        <h1 className="text-xl font-bold uppercase tracking-tight">Create Event</h1>
      </header>

      <PageTransition className="flex-1 p-6 space-y-8 overflow-y-auto pb-48">
        <form onSubmit={handleSubmit} className="space-y-8">
          {/* Basic Info */}
          <StaggerItem>
            <section className="space-y-4">
              <div className="space-y-2">
                <label className="text-[10px] font-bold uppercase tracking-widest text-text-secondary">Event Title</label>
                <input 
                  type="text" 
                  required
                  placeholder="e.g. Weekend Friendly Match"
                  className="w-full p-4 bg-gray-50 border border-black/5 rounded-[16px] focus:outline-none focus:border-primary transition-colors font-medium"
                  value={formData.title}
                  onChange={(e) => setFormData({...formData, title: e.target.value})}
                />
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div className="space-y-2">
                  <label className="text-[10px] font-bold uppercase tracking-widest text-text-secondary">Match Type</label>
                  <select 
                    className="w-full p-4 bg-gray-50 border border-black/5 rounded-[16px] focus:outline-none focus:border-primary transition-colors font-medium appearance-none"
                    value={formData.type}
                    onChange={(e) => setFormData({...formData, type: e.target.value})}
                  >
                    <option value="SINGLE">Singles</option>
                    <option value="DOUBLES">Doubles</option>
                    <option value="TRAINING">Training</option>
                  </select>
                </div>
                <div className="space-y-2">
                  <label className="text-[10px] font-bold uppercase tracking-widest text-text-secondary">NTRP Level</label>
                  <select 
                    className="w-full p-4 bg-gray-50 border border-black/5 rounded-[16px] focus:outline-none focus:border-primary transition-colors font-medium appearance-none"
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
                <label className="text-[10px] font-bold uppercase tracking-widest text-text-secondary flex items-center gap-1">
                  <MapPin size={12} /> Location
                </label>
                <input 
                  type="text" 
                  required
                  placeholder="Search court or enter address"
                  className="w-full p-4 bg-gray-50 border border-black/5 rounded-[16px] focus:outline-none focus:border-primary transition-colors font-medium"
                  value={formData.location}
                  onChange={(e) => setFormData({...formData, location: e.target.value})}
                />
              </div>

              <div className="grid grid-cols-2 gap-4">
                <div className="space-y-2">
                  <label className="text-[10px] font-bold uppercase tracking-widest text-text-secondary flex items-center gap-1">
                    <Calendar size={12} /> Date
                  </label>
                  <input 
                    type="date" 
                    required
                    className="w-full p-4 bg-gray-50 border border-black/5 rounded-[16px] focus:outline-none focus:border-primary transition-colors font-medium"
                    value={formData.date}
                    onChange={(e) => setFormData({...formData, date: e.target.value})}
                  />
                </div>
                <div className="space-y-2">
                  <label className="text-[10px] font-bold uppercase tracking-widest text-text-secondary flex items-center gap-1">
                    <Clock size={12} /> Time
                  </label>
                  <input 
                    type="time" 
                    required
                    className="w-full p-4 bg-gray-50 border border-black/5 rounded-[16px] focus:outline-none focus:border-primary transition-colors font-medium"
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
                <label className="text-[10px] font-bold uppercase tracking-widest text-text-secondary flex items-center gap-1">
                  <Users size={12} /> Total Spots
                </label>
                <div className="flex items-center gap-4">
                  <input 
                    type="range" 
                    min="1" 
                    max="8" 
                    className="flex-1 accent-primary"
                    value={formData.spots}
                    onChange={(e) => setFormData({...formData, spots: e.target.value})}
                  />
                  <span className="w-12 text-center font-bold text-lg">{formData.spots}</span>
                </div>
              </div>

              <div className="space-y-2">
                <label className="text-[10px] font-bold uppercase tracking-widest text-text-secondary flex items-center gap-1">
                  <AlignLeft size={12} /> Description
                </label>
                <textarea 
                  rows={4}
                  placeholder="Tell others about the match rules, court fees, etc."
                  className="w-full p-4 bg-gray-50 border border-black/5 rounded-[16px] focus:outline-none focus:border-primary transition-colors font-medium resize-none"
                  value={formData.description}
                  onChange={(e) => setFormData({...formData, description: e.target.value})}
                />
              </div>
            </section>
          </StaggerItem>

          {/* Submit Button */}
          <StaggerItem>
            <div className="fixed bottom-24 left-1/2 -translate-x-1/2 w-full max-w-md p-6 bg-white/80 backdrop-blur-md border-t border-black/5 z-40">
              <button 
                type="submit"
                className="w-full bg-black text-white font-bold uppercase tracking-widest py-4 rounded-[20px] hover:bg-primary transition-colors shadow-lg shadow-black/10"
              >
                Publish Event
              </button>
            </div>
          </StaggerItem>
        </form>
      </PageTransition>
    </div>
  );
}
