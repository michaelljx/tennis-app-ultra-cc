'use client';

import { Search } from 'lucide-react';

export function SearchPanel() {
  return (
    <div className="flex flex-col gap-4">
      <div className="relative">
        <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-contrast/40" size={18} />
        <input 
          type="text" 
          placeholder="搜索活动或球友..." 
          className="w-full bg-contrast/5 rounded-full py-2.5 pl-10 pr-4 text-sm outline-none focus:ring-2 focus:ring-accent/20 transition-all text-contrast placeholder:text-secondary" 
        />
      </div>
      <div className="flex gap-2 border-b border-contrast/5 pb-2">
        <button className="px-4 py-1.5 text-xs font-bold bg-accent text-base rounded-full">活动 (Events)</button>
        <button className="px-4 py-1.5 text-xs font-bold text-secondary hover:bg-contrast/10 rounded-full transition-colors">球友 (Players)</button>
      </div>
      <div className="text-center text-sm text-secondary py-8">
        输入关键字开始搜索
      </div>
    </div>
  );
}
