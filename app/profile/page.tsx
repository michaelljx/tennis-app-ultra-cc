'use client';

import Image from 'next/image';
import Link from 'next/link';
import { useState, useCallback } from 'react';
import { Settings, ChevronRight, ShieldCheck, UserCheck, Users, UserPlus, X, Search, Bell, Moon, Sun } from 'lucide-react';
import { PageTransition, StaggerItem } from '@/components/PageTransition';
import { useTheme } from 'next-themes';
import { useEffect } from 'react';
import { MediaFeedCard } from '@/components/MediaFeedCard';
import { Modal } from '@/components/Modal';
import { SearchPanel } from '@/components/SearchPanel';
import { NotificationList } from '@/components/NotificationList';
import { useAsync } from '@/hooks/use-async';
import { getCurrentUser } from '@/lib/services/auth';
import { getSocialUsers, getUserPosts, getActivityCalendar } from '@/lib/services/user';
import { getMediaSessions } from '@/lib/services/media';
import type { ActionItemProps, ProfileModalType } from '@/types';

export default function ProfilePage() {
  const [activeTab, setActiveTab] = useState<'posts' | 'records'>('posts');
  const [modalType, setModalType] = useState<ProfileModalType>(null);
  const { theme, setTheme } = useTheme();
  const [mounted, setMounted] = useState(false);

  useEffect(() => {
    // eslint-disable-next-line react-hooks/set-state-in-effect
    setMounted(true);
  }, []);

  const fetchUser = useCallback(() => getCurrentUser(), []);
  const fetchPosts = useCallback(() => getUserPosts(), []);
  const fetchCalendar = useCallback(() => getActivityCalendar(), []);
  const fetchMedia = useCallback(() => getMediaSessions(), []);

  const { data: user, loading: userLoading } = useAsync(fetchUser);
  const { data: posts, loading: postsLoading } = useAsync(fetchPosts);
  const { data: calendar, loading: calendarLoading } = useAsync(fetchCalendar);
  const { data: mediaSessions, loading: mediaLoading } = useAsync(fetchMedia);

  // Social modal type for fetching users
  const socialModalType = (modalType === 'following' || modalType === 'followers' || modalType === 'friends') ? modalType : null;
  const fetchSocial = useCallback(() => {
    if (!socialModalType) return Promise.resolve([]);
    return getSocialUsers(socialModalType);
  }, [socialModalType]);
  const { data: socialUsers, loading: socialLoading } = useAsync(fetchSocial);

  return (
    <PageTransition className="flex flex-col gap-6 p-4 pb-24 md:pb-8">
      {/* Header */}
      <StaggerItem>
        <header className="flex justify-between items-center py-2">
          <h1 className="text-2xl font-bold uppercase tracking-tight">Profile</h1>
          <div className="flex items-center gap-2">
            <button onClick={() => setModalType('search')} className="w-10 h-10 rounded-[10px] bg-surface flex items-center justify-center hover:bg-contrast/10 transition-colors">
              <Search size={20} />
            </button>
            <button onClick={() => setModalType('messages')} className="relative w-10 h-10 rounded-[10px] bg-surface flex items-center justify-center hover:bg-contrast/10 transition-colors">
              <Bell size={20} />
              <span className="absolute top-2.5 right-2.5 w-2 h-2 bg-red-500 rounded-full border border-base"></span>
            </button>
            <button onClick={() => setModalType('settings')} className="w-10 h-10 rounded-[10px] bg-surface flex items-center justify-center hover:bg-contrast/10 transition-colors">
              <Settings size={20} />
            </button>
          </div>
        </header>
      </StaggerItem>

      {/* User Info & Stats Overview */}
      <StaggerItem>
        <div className="bg-surface rounded-[24px] p-6 shadow-sm border border-contrast/5 flex flex-col gap-6 mb-2">
          {userLoading ? (
            <div className="animate-pulse flex items-center gap-6">
              <div className="w-24 h-24 rounded-full bg-contrast/10 shrink-0" />
              <div className="flex-1">
                <div className="h-6 bg-contrast/10 rounded w-1/2 mb-2" />
                <div className="h-3 bg-contrast/10 rounded w-1/3 mb-3" />
                <div className="flex gap-4">
                  <div className="h-4 bg-contrast/10 rounded w-12" />
                  <div className="h-4 bg-contrast/10 rounded w-12" />
                  <div className="h-4 bg-contrast/10 rounded w-12" />
                </div>
              </div>
            </div>
          ) : user && (
            <>
              {/* User Info */}
              <div className="flex items-center gap-6">
                <div className="relative w-24 h-24 rounded-full overflow-hidden border-4 border-base shadow-md shrink-0">
                  <Image src={user.avatar} alt="User Avatar" fill className="object-cover" />
                </div>
                <div>
                  <h2 className="text-2xl font-bold leading-tight mb-1">{user.name}</h2>
                  <div className="flex items-center gap-2 text-secondary text-[10px] font-mono uppercase tracking-[0.15em] mb-3">
                    <span>{user.location}</span>
                    <span>•</span>
                    <span className="text-accent font-bold">NTRP {user.ntrpLevel}</span>
                  </div>
                  <div className="flex items-center gap-4">
                    <button
                      onClick={() => setModalType('following')}
                      className="flex items-center gap-1.5 text-secondary hover:text-contrast transition-colors"
                      title="关注 (Following)"
                    >
                      <UserCheck size={16} />
                      <span className="text-xs font-bold">{user.followingCount}</span>
                    </button>
                    <button
                      onClick={() => setModalType('followers')}
                      className="flex items-center gap-1.5 text-secondary hover:text-contrast transition-colors"
                      title="粉丝 (Followers)"
                    >
                      <Users size={16} />
                      <span className="text-xs font-bold">{user.followersCount}</span>
                    </button>
                    <button
                      onClick={() => setModalType('friends')}
                      className="flex items-center gap-1.5 text-secondary hover:text-contrast transition-colors"
                      title="好友 (Friends)"
                    >
                      <UserPlus size={16} />
                      <span className="text-xs font-bold">{user.friendsCount}</span>
                    </button>
                  </div>
                </div>
              </div>

              {/* Stats Row */}
              <div className="grid grid-cols-3 gap-4">
                <div className="flex flex-col items-center justify-center p-4 border border-contrast/5 rounded-[14px] bg-contrast/5">
                  <span className="font-display text-2xl font-bold mb-1">{user.stats.totalSessions}</span>
                  <span className="text-[10px] font-bold uppercase text-secondary">运动记录</span>
                </div>
                <div className="flex flex-col items-center justify-center p-4 border border-contrast/5 rounded-[14px] bg-contrast/5">
                  <span className="font-display text-2xl font-bold mb-1">{user.stats.activeDays}</span>
                  <span className="text-[10px] font-bold uppercase text-secondary">运动天数</span>
                </div>
                <div className="flex flex-col items-center justify-center p-4 border border-contrast/5 rounded-[14px] bg-contrast/5">
                  <span className="font-display text-2xl font-bold mb-1">{user.stats.winRate}%</span>
                  <span className="text-[10px] font-bold uppercase text-secondary">总胜率</span>
                </div>
              </div>
            </>
          )}
        </div>
      </StaggerItem>

      {/* Activity Calendar */}
      <StaggerItem>
        <div className="bg-surface rounded-[20px] p-5 shadow-sm border border-contrast/5 flex items-center justify-between mb-2">
          {calendarLoading ? (
            <div className="animate-pulse flex items-center justify-between w-full">
              <div className="flex flex-col gap-2">
                <div className="h-12 bg-contrast/10 rounded w-16" />
                <div className="h-4 bg-contrast/10 rounded w-24" />
              </div>
              <div className="h-16 bg-contrast/10 rounded w-48" />
            </div>
          ) : (
            <>
              <div className="flex flex-col">
                <span className="font-display text-5xl font-bold leading-none mb-1">{calendar?.weekStreak ?? 0}</span>
                <span className="text-lg text-secondary">week streak</span>
              </div>

              <div className="flex items-center gap-4">
                <div className="flex flex-col">
                  <div className="relative h-4 mb-1 w-full">
                    <span className="absolute left-[25%] text-[10px] text-secondary">Jun</span>
                    <span className="absolute left-[55%] text-[10px] text-secondary">Sep</span>
                    <span className="absolute right-0 text-[10px] text-secondary">Mar</span>
                  </div>
                  <div className="grid grid-rows-4 grid-flow-col gap-1.5">
                    {Array.from({ length: 52 }).map((_, i) => {
                      const isActive = calendar?.activeDayIndices.includes(i) ?? false;
                      return (
                        <div
                          key={i}
                          className={`w-3 h-3 rounded-full ${isActive ? 'bg-accent' : 'bg-contrast/5'}`}
                        />
                      );
                    })}
                  </div>
                </div>
                <ChevronRight size={24} className="text-contrast/20" />
              </div>
            </>
          )}
        </div>
      </StaggerItem>

      {/* Subscription Card */}
      <div className="flex flex-col gap-2">
        <StaggerItem>
          <div className="relative bg-surface rounded-[20px] p-5 shadow-sm border border-contrast/5 overflow-hidden flex items-center justify-between">
            <div className="absolute left-0 top-0 bottom-0 w-1.5 bg-accent" />

            <div className="flex flex-col gap-1.5 pl-2">
              <div className="flex items-center gap-2">
                <ShieldCheck size={20} className="text-accent" />
                <span className="text-lg font-bold">TennisAI Pro</span>
              </div>
              <span className="text-sm text-secondary">已解锁无限次 AI 姿态分析</span>
            </div>

            <Link href="/profile/subscription">
              <button className="bg-accent hover:bg-accent/80 transition-colors text-base text-sm font-bold px-4 py-2 rounded-full">
                管理订阅
              </button>
            </Link>
          </div>
        </StaggerItem>
      </div>

      {/* Tabs & Content */}
      <div className="mt-6">
        <StaggerItem>
          <div className="flex items-center gap-6 border-b border-contrast/5 mb-4">
            <button
              className={`pb-2 text-[10px] font-bold uppercase tracking-[0.15em] transition-colors relative ${activeTab === 'posts' ? 'text-accent' : 'text-secondary hover:text-accent'}`}
              onClick={() => setActiveTab('posts')}
            >
              Posts
              {activeTab === 'posts' && (
                <div className="absolute bottom-0 left-0 w-full h-0.5 bg-accent" />
              )}
            </button>
            <button
              className={`pb-2 text-[10px] font-bold uppercase tracking-[0.15em] transition-colors relative ${activeTab === 'records' ? 'text-accent' : 'text-secondary hover:text-accent'}`}
              onClick={() => setActiveTab('records')}
            >
              Records
              {activeTab === 'records' && (
                <div className="absolute bottom-0 left-0 w-full h-0.5 bg-accent" />
              )}
            </button>
          </div>
        </StaggerItem>

        {activeTab === 'posts' ? (
          postsLoading ? (
            <div className="grid grid-cols-3 gap-2">
              {[1, 2, 3, 4, 5, 6].map((i) => (
                <StaggerItem key={i}>
                  <div className="aspect-square rounded-[10px] bg-contrast/10 animate-pulse" />
                </StaggerItem>
              ))}
            </div>
          ) : (
            <div className="grid grid-cols-3 gap-2">
              {posts?.map((url, i) => (
                <StaggerItem key={i}>
                  <div className="aspect-square relative rounded-[10px] overflow-hidden bg-surface cursor-pointer hover:opacity-80 transition-opacity">
                    <Image src={url} alt="Post thumbnail" fill className="object-cover" />
                  </div>
                </StaggerItem>
              ))}
            </div>
          )
        ) : (
          mediaLoading ? (
            <div className="flex flex-col gap-6">
              {[1, 2].map((i) => (
                <StaggerItem key={i}>
                  <div className="h-48 bg-contrast/10 rounded-[14px] animate-pulse" />
                </StaggerItem>
              ))}
            </div>
          ) : (
            <div className="flex flex-col gap-6">
              {mediaSessions?.map((session) => (
                <StaggerItem key={session.id}>
                  <MediaFeedCard session={session} />
                </StaggerItem>
              ))}
            </div>
          )
        )}
      </div>

      {/* Modal */}
      <Modal
        isOpen={modalType !== null}
        onClose={() => setModalType(null)}
        title={
          modalType === 'following' ? '关注 (Following)' :
          modalType === 'followers' ? '粉丝 (Followers)' :
          modalType === 'friends' ? '好友 (Friends)' :
          modalType === 'search' ? '搜索 (Search)' :
          modalType === 'messages' ? '消息 (Messages)' :
          modalType === 'settings' ? '设置 (Settings)' : ''
        }
      >
        {(modalType === 'following' || modalType === 'followers' || modalType === 'friends') && (
          socialLoading ? (
            [1, 2, 3, 4].map(i => (
              <div key={i} className="flex items-center gap-3 animate-pulse">
                <div className="w-12 h-12 rounded-full bg-contrast/10" />
                <div className="flex-1">
                  <div className="h-4 bg-contrast/10 rounded w-1/3 mb-1" />
                  <div className="h-3 bg-contrast/10 rounded w-1/4" />
                </div>
              </div>
            ))
          ) : (
            socialUsers?.map(u => (
              <div key={u.id} className="flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <div className="w-12 h-12 rounded-full bg-contrast/10 overflow-hidden relative">
                    <Image src={u.avatar} alt="User" fill className="object-cover" />
                  </div>
                  <div className="flex flex-col">
                    <span className="font-bold text-sm">{u.name}</span>
                    <span className="text-[10px] uppercase tracking-[0.15em] font-bold text-secondary">NTRP {u.ntrpLevel}</span>
                  </div>
                </div>
                <button className="px-4 py-1.5 text-xs font-bold bg-contrast/5 rounded-full hover:bg-contrast/10 transition-colors">
                  管理
                </button>
              </div>
            ))
          )
        )}
        {modalType === 'search' && <SearchPanel />}
        {modalType === 'messages' && <NotificationList />}
        {modalType === 'settings' && (
          <div className="flex flex-col gap-4">
            <div className="flex items-center justify-between p-4 bg-contrast/5 rounded-2xl">
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 rounded-full bg-accent/10 flex items-center justify-center text-accent">
                  {mounted && theme === 'dark' ? <Moon size={20} /> : <Sun size={20} />}
                </div>
                <div className="flex flex-col">
                  <span className="font-bold text-sm">外观 (Appearance)</span>
                  <span className="text-[10px] text-secondary">切换深色/浅色模式</span>
                </div>
              </div>
              <div className="flex bg-surface rounded-lg p-1 border border-contrast/5">
                <button
                  onClick={() => setTheme('light')}
                  className={`px-3 py-1.5 rounded-md text-xs font-bold transition-colors ${
                    mounted && theme === 'light'
                      ? 'bg-accent text-base shadow-sm'
                      : 'text-secondary hover:text-accent'
                  }`}
                >
                  浅色
                </button>
                <button
                  onClick={() => setTheme('dark')}
                  className={`px-3 py-1.5 rounded-md text-xs font-bold transition-colors ${
                    mounted && theme === 'dark'
                      ? 'bg-accent text-base shadow-sm'
                      : 'text-secondary hover:text-accent'
                  }`}
                >
                  深色
                </button>
              </div>
            </div>
          </div>
        )}
      </Modal>
    </PageTransition>
  );
}
