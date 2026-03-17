import { simulateNetwork, isMockMode } from './_helpers';
import type { Notification, NotificationCategory } from '@/types';

const mockNotifications: Notification[] = [
  {
    id: 'n1',
    category: 'system',
    title: '系统通知',
    content: '您的会员订阅即将在 3 天后到期，请及时续费以继续享受 Pro 特权。',
    isRead: false,
    createdAt: '2026-03-17T10:00:00Z',
  },
  {
    id: 'n2',
    category: 'system',
    title: '系统通知',
    content: '您的 AI 分析报告已生成，点击查看详情。',
    isRead: false,
    createdAt: '2026-03-17T08:00:00Z',
  },
  {
    id: 'n3',
    category: 'system',
    title: '系统通知',
    content: '新版本已发布，更新后体验更多功能。',
    isRead: true,
    createdAt: '2026-03-16T15:00:00Z',
  },
];

export async function getNotifications(category?: NotificationCategory): Promise<Notification[]> {
  if (isMockMode()) {
    const filtered = category
      ? mockNotifications.filter((n) => n.category === category)
      : mockNotifications;
    return simulateNetwork(filtered);
  }

  const { createClient } = await import('@/lib/supabase/client');
  const supabase = createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return [];

  let query = supabase
    .from('notifications')
    .select('id, category, title, content, is_read, created_at')
    .eq('user_id', user.id)
    .order('created_at', { ascending: false });

  if (category) {
    query = query.eq('category', category);
  }

  const { data } = await query;
  if (!data) return [];

  type NotifRow = {
    id: string;
    category: NotificationCategory;
    title: string;
    content: string;
    is_read: boolean;
    created_at: string;
  };
  return (data as unknown as NotifRow[]).map((n) => ({
    id: n.id,
    category: n.category,
    title: n.title,
    content: n.content,
    isRead: n.is_read,
    createdAt: n.created_at,
  }));
}
