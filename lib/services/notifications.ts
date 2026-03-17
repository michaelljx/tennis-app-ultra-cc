import { simulateNetwork } from './_helpers';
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
  const filtered = category
    ? mockNotifications.filter((n) => n.category === category)
    : mockNotifications;
  return simulateNetwork(filtered);
}
