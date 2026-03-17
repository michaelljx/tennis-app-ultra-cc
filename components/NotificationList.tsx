'use client';

import { useState, useCallback } from 'react';
import { Bell } from 'lucide-react';
import { useAsync } from '@/hooks/use-async';
import { getNotifications } from '@/lib/services/notifications';
import type { NotificationCategory } from '@/types';

export function NotificationList() {
  const [activeCategory, setActiveCategory] = useState<NotificationCategory>('system');

  const fetcher = useCallback(() => getNotifications(activeCategory), [activeCategory]);
  const { data: notifications, loading } = useAsync(fetcher);

  const categories: { key: NotificationCategory; label: string }[] = [
    { key: 'system', label: '系统消息' },
    { key: 'activity', label: '活动消息' },
    { key: 'personal', label: '个人私信' },
  ];

  return (
    <div className="flex flex-col gap-4">
      <div className="flex gap-2 border-b border-contrast/5 pb-2 overflow-x-auto scrollbar-hide">
        {categories.map((cat) => (
          <button
            key={cat.key}
            onClick={() => setActiveCategory(cat.key)}
            className={`px-4 py-1.5 text-xs font-bold rounded-full whitespace-nowrap transition-colors ${
              activeCategory === cat.key
                ? 'bg-accent text-base'
                : 'text-secondary hover:bg-contrast/10'
            }`}
          >
            {cat.label}
          </button>
        ))}
      </div>
      <div className="flex flex-col gap-3">
        {loading ? (
          [1, 2, 3].map((i) => (
            <div key={i} className="flex gap-3 p-3 rounded-2xl bg-contrast/5 animate-pulse">
              <div className="w-10 h-10 rounded-full bg-contrast/10 flex-shrink-0" />
              <div className="flex-1 flex flex-col gap-2">
                <div className="h-4 bg-contrast/10 rounded w-1/3" />
                <div className="h-3 bg-contrast/10 rounded w-full" />
              </div>
            </div>
          ))
        ) : (
          notifications?.map((n) => (
            <div key={n.id} className="flex gap-3 p-3 rounded-2xl bg-contrast/5">
              <div className="w-10 h-10 rounded-full bg-accent/10 flex items-center justify-center flex-shrink-0 text-accent">
                <Bell size={18} />
              </div>
              <div className="flex flex-col gap-1">
                <div className="flex items-center justify-between">
                  <span className="font-bold text-sm">{n.title}</span>
                  <span className="text-[10px] uppercase tracking-[0.15em] font-bold text-secondary">2小时前</span>
                </div>
                <p className="text-xs text-secondary line-clamp-2">{n.content}</p>
              </div>
            </div>
          ))
        )}
      </div>
    </div>
  );
}
