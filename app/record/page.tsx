'use client';

import { Camera, Settings, Video, X } from 'lucide-react';
import Link from 'next/link';

export default function RecordPage() {
  return (
    <div className="fixed inset-0 bg-base z-50 flex flex-col text-contrast">
      {/* Top Bar */}
      <div>
        <div className="flex justify-between items-center p-6 pt-safe-top">
          <Link href="/" className="w-10 h-10 rounded-full bg-contrast/5 flex items-center justify-center hover:bg-contrast/10 transition-colors">
            <X size={24} />
          </Link>
          <div className="flex items-center gap-2 bg-contrast/5 px-4 py-2 rounded-full">
            <div className="w-2 h-2 rounded-full bg-red-500 animate-pulse" />
            <span className="font-mono text-sm font-bold tracking-widest">00:00:00</span>
          </div>
          <button className="w-10 h-10 rounded-full bg-contrast/5 flex items-center justify-center hover:bg-contrast/10 transition-colors">
            <Settings size={20} />
          </button>
        </div>
      </div>

      {/* Camera Viewfinder Area */}
      <div className="flex-1 relative flex items-center justify-center">
        {/* Mock Camera Feed */}
        <div className="absolute inset-0 bg-[url('https://picsum.photos/seed/tennis-court-view/800/1200')] bg-cover bg-center opacity-40" />
        
        {/* Alignment Guides */}
        <div className="absolute inset-x-12 top-1/4 bottom-1/4 border-2 border-contrast/20 border-dashed rounded-[32px] pointer-events-none flex items-center justify-center">
          <div className="text-center">
            <Camera size={48} className="mx-auto mb-4 opacity-50" />
            <p className="font-bold uppercase tracking-widest text-sm opacity-50">Align Court Here</p>
          </div>
        </div>
      </div>

      {/* Bottom Controls */}
      <div>
        <div className="p-8 pb-safe-bottom flex flex-col items-center gap-8 bg-gradient-to-t from-base/80 to-transparent">
          {/* Mode Selector */}
          <div className="flex gap-6 text-xs font-bold uppercase tracking-wider">
            <button className="opacity-50 hover:opacity-100 transition-opacity">Match</button>
            <button className="text-accent border-b-2 border-accent pb-1">Training</button>
            <button className="opacity-50 hover:opacity-100 transition-opacity">Rally</button>
          </div>

          {/* Record Button */}
          <div className="flex items-center justify-center gap-12">
            <button className="w-12 h-12 rounded-full bg-contrast/5 flex items-center justify-center hover:bg-contrast/10 transition-colors">
              <Video size={20} />
            </button>
            
            <button className="w-20 h-20 rounded-full border-4 border-contrast flex items-center justify-center p-1 group">
              <div className="w-full h-full bg-accent rounded-full group-hover:scale-95 transition-transform duration-200" />
            </button>

            <button className="w-12 h-12 rounded-full bg-contrast/5 flex items-center justify-center hover:bg-contrast/10 transition-colors">
              <div className="w-6 h-6 rounded-sm border-2 border-contrast" />
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
