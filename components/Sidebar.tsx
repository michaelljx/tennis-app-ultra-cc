'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { Home, Calendar, Plus, BarChart2, User } from 'lucide-react';
import { cn } from '@/lib/utils';
import { NAV_ITEMS } from '@/lib/constants/navigation';

const iconMap = {
  Home: Home,
  Calendar: Calendar,
  Plus: Plus,
  BarChart2: BarChart2,
  User: User,
};

export function Sidebar() {
  const pathname = usePathname();

  return (
    <aside className="hidden md:flex fixed left-0 top-0 bottom-0 w-60 flex-col bg-base border-r border-contrast/5 z-50">
      {/* Brand */}
      <div className="p-6 pb-4">
        <h1 className="font-display text-2xl font-bold tracking-wider text-accent">ACE</h1>
        <p className="text-[10px] font-mono text-secondary uppercase tracking-widest mt-0.5">Tennis AI</p>
      </div>

      {/* Nav */}
      <nav className="flex-1 px-3 flex flex-col gap-1">
        {NAV_ITEMS.map((item) => {
          const Icon = iconMap[item.iconName];
          const isActive = pathname === item.href;

          if (item.isAction) {
            return (
              <Link
                key={item.href}
                href={item.href}
                className="flex items-center gap-3 px-4 py-3 my-2 rounded-[14px] bg-accent text-base font-bold uppercase tracking-wider text-sm transition-colors hover:bg-accent/90"
              >
                <Icon size={20} strokeWidth={2.5} />
                {item.label}
              </Link>
            );
          }

          return (
            <Link
              key={item.href}
              href={item.href}
              className={cn(
                'flex items-center gap-3 px-4 py-3 rounded-[14px] text-sm font-bold uppercase tracking-wider transition-colors',
                isActive
                  ? 'bg-contrast/5 text-accent'
                  : 'text-secondary hover:text-contrast hover:bg-contrast/5'
              )}
            >
              <Icon
                size={20}
                className={cn(isActive ? 'text-accent' : 'text-secondary')}
              />
              {item.label}
            </Link>
          );
        })}
      </nav>
    </aside>
  );
}
