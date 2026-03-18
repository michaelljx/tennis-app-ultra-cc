export interface NavItem {
  href: string;
  label: string;
  iconName: 'Home' | 'Calendar' | 'Plus' | 'BarChart2' | 'User';
  isAction?: boolean;
}

export const NAV_ITEMS: NavItem[] = [
  { href: '/', label: 'Home', iconName: 'Home' },
  { href: '/activity', label: 'Events', iconName: 'Calendar' },
  { href: '/analysis', label: 'Analyze', iconName: 'Plus', isAction: true },
  { href: '/data', label: 'Data', iconName: 'BarChart2' },
  { href: '/profile', label: 'My', iconName: 'User' },
];
