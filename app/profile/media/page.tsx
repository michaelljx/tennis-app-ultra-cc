'use client';

import { useCallback } from 'react';
import { ArrowLeft } from 'lucide-react';
import Link from 'next/link';
import { PageTransition, StaggerItem } from '@/components/PageTransition';
import { MediaFeedCard } from '@/components/MediaFeedCard';
import { useAsync } from '@/hooks/use-async';
import { getMediaSessions } from '@/lib/services/media';

export default function MediaCenterPage() {
  const fetchMedia = useCallback(() => getMediaSessions(), []);
  const { data: mediaSessions, loading } = useAsync(fetchMedia);

  return (
    <PageTransition className="flex flex-col min-h-screen pb-24">
      {/* Header */}
      <header className="sticky top-0 z-50 bg-base/80 backdrop-blur-md border-b border-contrast/5 px-4 py-4 flex items-center gap-4">
        <Link href="/profile" className="w-10 h-10 rounded-full bg-surface border border-contrast/5 flex items-center justify-center hover:bg-contrast/5 transition-colors">
          <ArrowLeft size={20} />
        </Link>
        <h1 className="text-xl font-bold uppercase tracking-tight">Media Center</h1>
      </header>

      <div className="p-4 flex flex-col gap-6">
        {loading ? (
          [1, 2].map((i) => (
            <StaggerItem key={i}>
              <div className="h-48 bg-contrast/10 rounded-[14px] animate-pulse" />
            </StaggerItem>
          ))
        ) : (
          mediaSessions?.map((session) => (
            <StaggerItem key={session.id}>
              <MediaFeedCard session={session} />
            </StaggerItem>
          ))
        )}
      </div>
    </PageTransition>
  );
}
