'use client';

import { useState, useCallback } from 'react';
import { Upload, Video, Activity, X, PlayCircle } from 'lucide-react';
import { useRouter } from 'next/navigation';
import Link from 'next/link';
import Image from 'next/image';
import { useAsync } from '@/hooks/use-async';
import { getVideoGallery, getPicGallery } from '@/lib/services/gallery';

export default function AnalysisPage() {
  const router = useRouter();
  const [activeTab, setActiveTab] = useState<'video' | 'pic'>('video');

  const fetchVideos = useCallback(() => getVideoGallery(), []);
  const fetchPics = useCallback(() => getPicGallery(), []);
  const { data: galleryData, loading: videosLoading } = useAsync(fetchVideos);
  const { data: picData, loading: picsLoading } = useAsync(fetchPics);

  return (
    <div className="fixed inset-0 bg-base z-50 flex flex-col animate-in fade-in duration-300 overflow-y-auto">
      {/* Header */}
      <div className="sticky top-0 bg-base z-10 border-b border-contrast/5">
        <header className="flex justify-between items-center p-6 pt-safe-top">
          <h1 className="text-2xl font-bold uppercase tracking-tight">New Analysis</h1>
          <button
            onClick={() => router.back()}
            className="w-10 h-10 rounded-full bg-contrast/5 flex items-center justify-center hover:bg-contrast/10 transition-colors"
          >
            <X size={24} />
          </button>
        </header>
      </div>

      {/* Main Options */}
      <div className="p-6 flex flex-col gap-6">
        <div>
          <Link href="/record" className="block group">
            <div className="bg-surface text-contrast rounded-[24px] p-8 flex flex-col items-center justify-center gap-4 hover:scale-[1.02] transition-transform duration-300 shadow-xl border border-contrast/5">
              <div className="w-16 h-16 rounded-full bg-contrast/5 flex items-center justify-center group-hover:bg-accent group-hover:text-base transition-colors duration-300">
                <Video size={32} />
              </div>
              <div className="text-center">
                <h2 className="text-xl font-bold uppercase tracking-wider mb-2">Record</h2>
                <p className="text-sm text-secondary">Capture your swing with AI camera</p>
              </div>
            </div>
          </Link>
        </div>

        <div className="grid grid-cols-2 md:grid-cols-3 gap-6">
          <div>
            <Link href="/upload" className="w-full bg-surface border border-contrast/5 rounded-[24px] p-6 flex flex-col items-center justify-center gap-4 hover:bg-contrast/5 hover:scale-[1.02] transition-all duration-300 group">
              <div className="w-12 h-12 rounded-full bg-contrast/5 flex items-center justify-center group-hover:bg-accent group-hover:text-base transition-colors duration-300">
                <Upload size={24} />
              </div>
              <div className="text-center">
                <h2 className="text-sm font-bold uppercase tracking-wider mb-1">Upload</h2>
                <p className="text-[10px] text-secondary">From gallery</p>
              </div>
            </Link>
          </div>

          <div>
            <button className="w-full bg-surface border border-contrast/5 text-contrast rounded-[24px] p-6 flex flex-col items-center justify-center gap-4 hover:scale-[1.02] transition-all duration-300 group">
              <div className="w-12 h-12 rounded-full bg-contrast/5 flex items-center justify-center group-hover:bg-accent group-hover:text-base transition-colors duration-300">
                <Activity size={24} />
              </div>
              <div className="text-center">
                <h2 className="text-sm font-bold uppercase tracking-wider mb-1">Analyze</h2>
                <p className="text-[10px] text-secondary">Past sessions</p>
              </div>
            </button>
          </div>
        </div>
      </div>

      {/* Gallery Section */}
      <div className="p-6 pt-0 pb-24 md:pb-8 flex flex-col gap-6">
        <div className="flex items-center justify-between">
          <h2 className="text-xl font-bold uppercase tracking-tight">Gallery</h2>

          {/* Tab Filter */}
          <div className="flex bg-contrast/5 rounded-lg p-1">
            <button
              onClick={() => setActiveTab('video')}
              className={`px-4 py-1.5 rounded-md text-sm font-bold uppercase tracking-wider transition-colors ${
                activeTab === 'video'
                  ? 'bg-accent text-base shadow-sm'
                  : 'text-secondary hover:text-accent'
              }`}
            >
              Video
            </button>
            <button
              onClick={() => setActiveTab('pic')}
              className={`px-4 py-1.5 rounded-md text-sm font-bold uppercase tracking-wider transition-colors ${
                activeTab === 'pic'
                  ? 'bg-accent text-base shadow-sm'
                  : 'text-secondary hover:text-accent'
              }`}
            >
              Pic
            </button>
          </div>
        </div>

        <div className="flex flex-col gap-6">
          {activeTab === 'video' ? (
            videosLoading ? (
              [1, 2].map((i) => (
                <div key={i} className="flex flex-col gap-3 animate-pulse">
                  <div className="h-4 bg-contrast/10 rounded w-1/3" />
                  <div className="bg-surface border border-contrast/5 rounded-2xl p-4 flex gap-4">
                    <div className="w-24 h-24 bg-contrast/10 rounded-xl shrink-0" />
                    <div className="flex-1 flex flex-col gap-3 justify-center">
                      <div className="h-3 bg-contrast/10 rounded w-1/2" />
                      <div className="h-3 bg-contrast/10 rounded w-1/3" />
                    </div>
                  </div>
                </div>
              ))
            ) : (
              galleryData?.map((group, i) => (
                <div key={i} className="flex flex-col gap-3">
                  <h3 className="text-sm font-bold text-secondary uppercase tracking-wider">{group.date}</h3>
                  <div className="flex flex-col gap-3">
                    {group.videos.map(video => (
                      <div key={video.id} className="bg-surface border border-contrast/5 rounded-2xl p-4 flex gap-4 shadow-sm hover:shadow-md transition-shadow">
                        <div className="w-24 h-24 bg-contrast/10 rounded-xl overflow-hidden relative shrink-0">
                          <Image src={video.thumbnail} alt="Video thumbnail" fill className="object-cover" referrerPolicy="no-referrer" />
                          <div className="absolute inset-0 bg-black/20 flex items-center justify-center opacity-0 hover:opacity-100 transition-opacity cursor-pointer">
                            <PlayCircle className="text-contrast" size={32} />
                          </div>
                          <div className="absolute bottom-1 right-1 bg-black/70 text-contrast text-[10px] px-1.5 py-0.5 rounded font-mono">
                            {video.time}
                          </div>
                        </div>
                        <div className="flex-1 flex flex-col justify-center">
                          <div className="grid grid-cols-2 gap-x-2 gap-y-3">
                            <div className="flex flex-col">
                              <span className="text-[10px] text-secondary uppercase font-bold tracking-wider">Total Clips</span>
                              <span className="font-mono font-bold text-sm">{video.totalClips}</span>
                            </div>
                            <div className="flex flex-col">
                              <span className="text-[10px] text-secondary uppercase font-bold tracking-wider">Longest Rally</span>
                              <span className="font-mono font-bold text-sm">{video.longestRally} <span className="text-xs font-sans font-normal text-secondary">shots</span></span>
                            </div>
                            <div className="flex flex-col">
                              <span className="text-[10px] text-secondary uppercase font-bold tracking-wider">5+ Rallies</span>
                              <span className="font-mono font-bold text-sm">{video.over5Rallies}</span>
                            </div>
                            <div className="flex flex-col">
                              <span className="text-[10px] text-secondary uppercase font-bold tracking-wider">Perfect Swings</span>
                              <span className="font-mono font-bold text-sm">{video.perfectSwings}</span>
                            </div>
                          </div>
                        </div>
                      </div>
                    ))}
                  </div>
                </div>
              ))
            )
          ) : (
            picsLoading ? (
              [1, 2].map((i) => (
                <div key={i} className="flex flex-col gap-3 animate-pulse">
                  <div className="h-4 bg-contrast/10 rounded w-1/3" />
                  <div className="grid grid-cols-2 gap-3">
                    <div className="aspect-[4/3] bg-contrast/10 rounded-2xl" />
                    <div className="aspect-[4/3] bg-contrast/10 rounded-2xl" />
                  </div>
                </div>
              ))
            ) : (
              picData?.map((group, i) => (
                <div key={i} className="flex flex-col gap-3">
                  <h3 className="text-sm font-bold text-secondary uppercase tracking-wider">{group.date}</h3>
                  <div className="grid grid-cols-2 gap-3">
                    {group.pics.map(pic => (
                      <div key={pic.id} className="bg-surface border border-contrast/5 rounded-2xl overflow-hidden shadow-sm hover:shadow-md transition-shadow">
                        <div className="aspect-[4/3] bg-contrast/10 relative">
                          <Image src={pic.thumbnail} alt={pic.title} fill className="object-cover" referrerPolicy="no-referrer" />
                          <div className="absolute bottom-1 right-1 bg-black/70 text-contrast text-[10px] px-1.5 py-0.5 rounded font-mono">
                            {pic.time}
                          </div>
                        </div>
                        <div className="p-3">
                          <span className="text-xs font-bold uppercase tracking-wider">{pic.title}</span>
                        </div>
                      </div>
                    ))}
                  </div>
                </div>
              ))
            )
          )}
        </div>
      </div>
    </div>
  );
}
