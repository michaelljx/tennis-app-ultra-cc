'use client';

import { Bell } from 'lucide-react';

export function NotificationList() {
  return (
    <div className="flex flex-col gap-4">
      <div className="flex gap-2 border-b border-contrast/5 pb-2 overflow-x-auto scrollbar-hide">
        <button className="px-4 py-1.5 text-xs font-bold bg-accent text-base rounded-full whitespace-nowrap">系统消息</button>
        <button className="px-4 py-1.5 text-xs font-bold text-secondary hover:bg-contrast/10 rounded-full transition-colors whitespace-nowrap">活动消息</button>
        <button className="px-4 py-1.5 text-xs font-bold text-secondary hover:bg-contrast/10 rounded-full transition-colors whitespace-nowrap">个人私信</button>
      </div>
      <div className="flex flex-col gap-3">
        {[1, 2, 3].map(i => (
          <div key={i} className="flex gap-3 p-3 rounded-2xl bg-contrast/5">
            <div className="w-10 h-10 rounded-full bg-accent/10 flex items-center justify-center flex-shrink-0 text-accent">
              <Bell size={18} />
            </div>
            <div className="flex flex-col gap-1">
              <div className="flex items-center justify-between">
                <span className="font-bold text-sm">系统通知</span>
                <span className="text-[10px] uppercase tracking-[0.15em] font-bold text-secondary">2小时前</span>
              </div>
              <p className="text-xs text-secondary line-clamp-2">
                您的会员订阅即将在 3 天后到期，请及时续费以继续享受 Pro 特权。
              </p>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
