'use client';

import { useState } from 'react';
import { ArrowLeft, Upload as UploadIcon, Calendar, Clock, MapPin, FileVideo, ChevronRight } from 'lucide-react';
import { useRouter } from 'next/navigation';
import Link from 'next/link';

export default function UploadPage() {
  const router = useRouter();
  const [date, setDate] = useState('');
  const [duration, setDuration] = useState('');
  const [location, setLocation] = useState('');
  const [file, setFile] = useState<File | null>(null);

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files && e.target.files.length > 0) {
      setFile(e.target.files[0]);
    }
  };

  const handleAnalyze = () => {
    // In a real app, this would upload the file and start analysis
    // For now, we'll just navigate to a processing or results page
    // or back to the home page.
    alert('Analysis started!');
    router.push('/');
  };

  return (
    <div className="min-h-screen bg-bg-primary flex flex-col animate-in slide-in-from-bottom-4 duration-300">
      {/* Header */}
      <header className="flex items-center justify-between p-4 pt-safe-top border-b border-black/5 bg-white sticky top-0 z-10">
        <div className="flex items-center gap-4">
          <button 
            onClick={() => router.back()}
            className="w-10 h-10 rounded-full bg-black/5 flex items-center justify-center hover:bg-black/10 transition-colors"
          >
            <ArrowLeft size={20} />
          </button>
          <h1 className="text-xl font-bold uppercase tracking-tight">Upload Video</h1>
        </div>
      </header>

      {/* Main Content */}
      <main className="flex-1 p-4 flex flex-col gap-6 max-w-md mx-auto w-full">
        
        {/* File Upload Area */}
        <div className="mt-4">
          <label className="block text-sm font-bold uppercase tracking-wider text-text-secondary mb-2">
            Select File
          </label>
          <div className="relative border-2 border-dashed border-black/20 rounded-2xl p-8 flex flex-col items-center justify-center gap-4 bg-white hover:bg-black/5 transition-colors cursor-pointer overflow-hidden group">
            <input 
              type="file" 
              accept="video/*" 
              onChange={handleFileChange}
              className="absolute inset-0 opacity-0 cursor-pointer z-10"
            />
            <div className="w-16 h-16 rounded-full bg-black/5 flex items-center justify-center group-hover:scale-110 transition-transform duration-300">
              {file ? <FileVideo size={32} className="text-primary" /> : <UploadIcon size={32} className="text-text-secondary" />}
            </div>
            <div className="text-center">
              <p className="font-medium text-lg">
                {file ? file.name : 'Tap to select video'}
              </p>
              <p className="text-sm text-text-secondary mt-1">
                {file ? `${(file.size / (1024 * 1024)).toFixed(2)} MB` : 'MP4, MOV up to 500MB'}
              </p>
            </div>
          </div>
        </div>

        {/* Form Fields */}
        <div className="flex flex-col gap-4 bg-white p-5 rounded-2xl border border-black/5 shadow-sm">
          {/* Date */}
          <div className="flex flex-col gap-2">
            <label className="flex items-center gap-2 text-sm font-bold uppercase tracking-wider text-text-secondary">
              <Calendar size={16} />
              Date
            </label>
            <input 
              type="date" 
              value={date}
              onChange={(e) => setDate(e.target.value)}
              className="w-full bg-black/5 border-none rounded-xl px-4 py-3 font-medium outline-none focus:ring-2 focus:ring-primary/50 transition-all"
            />
          </div>

          {/* Duration */}
          <div className="flex flex-col gap-2">
            <label className="flex items-center gap-2 text-sm font-bold uppercase tracking-wider text-text-secondary">
              <Clock size={16} />
              Duration (mins)
            </label>
            <input 
              type="number" 
              placeholder="e.g. 60"
              value={duration}
              onChange={(e) => setDuration(e.target.value)}
              className="w-full bg-black/5 border-none rounded-xl px-4 py-3 font-medium outline-none focus:ring-2 focus:ring-primary/50 transition-all"
            />
          </div>

          {/* Location */}
          <div className="flex flex-col gap-2">
            <label className="flex items-center gap-2 text-sm font-bold uppercase tracking-wider text-text-secondary">
              <MapPin size={16} />
              Location
            </label>
            <input 
              type="text" 
              placeholder="e.g. Central Park Courts"
              value={location}
              onChange={(e) => setLocation(e.target.value)}
              className="w-full bg-black/5 border-none rounded-xl px-4 py-3 font-medium outline-none focus:ring-2 focus:ring-primary/50 transition-all"
            />
          </div>
        </div>

        {/* Analyze Button */}
        <div className="mt-auto pt-6 pb-8">
          <button 
            onClick={handleAnalyze}
            disabled={!file}
            className="w-full bg-primary text-white rounded-full py-4 px-6 font-bold text-lg flex items-center justify-center gap-2 hover:bg-primary/90 transition-colors disabled:opacity-50 disabled:cursor-not-allowed shadow-lg shadow-primary/20"
          >
            Analyze Video
            <ChevronRight size={20} />
          </button>
        </div>
      </main>
    </div>
  );
}
