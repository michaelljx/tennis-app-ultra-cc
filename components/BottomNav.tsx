'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { Home, Calendar, Plus, BarChart2, User } from 'lucide-react';
import { cn } from '@/lib/utils';

export function BottomNav() {
  const pathname = usePathname();

  return (
    <div className="md:hidden fixed bottom-0 left-0 right-0 bg-base border-t border-contrast/5 pb-safe z-50">
      <div className="flex justify-around items-center h-16 px-4 max-w-md mx-auto">
        <NavItem href="/" icon={<Home size={24} />} isActive={pathname === '/'} label="Home" />
        <NavItem href="/activity" icon={<Calendar size={24} />} isActive={pathname === '/activity'} label="Events" />
        
        {/* Record Button */}
        <div className="relative -top-5">
          <Link href="/analysis" className="block">
            <div className="w-[60px] h-[60px] bg-accent rounded-full flex items-center justify-center text-base transition-colors duration-200 hover:bg-accent/90 shadow-lg shadow-accent/20">
              <Plus size={32} strokeWidth={2.5} />
            </div>
          </Link>
        </div>

        <NavItem href="/data" icon={<BarChart2 size={24} />} isActive={pathname === '/data'} label="Data" />
        <NavItem href="/profile" icon={<User size={24} />} isActive={pathname === '/profile'} label="My" />
      </div>
    </div>
  );
}

function NavItem({ href, icon, isActive, label }: { href: string; icon: React.ReactNode; isActive: boolean; label: string }) {
  return (
    <Link href={href} className="flex flex-col items-center justify-center w-16 h-full">
      <div className={cn(
        "transition-colors duration-200",
        isActive ? "text-accent" : "text-secondary hover:text-contrast"
      )}>
        {icon}
      </div>
      <span className={cn(
        "text-[10px] mt-1 font-bold tracking-wider uppercase",
        isActive ? "text-accent" : "text-secondary"
      )}>
        {label}
      </span>
    </Link>
  );
}
