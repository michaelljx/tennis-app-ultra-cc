// ============================================================
// Core Data Models — Tennis App
// ============================================================

import type React from 'react';

// --- User & Auth ---

export interface User {
  id: string;
  email: string;
  name: string;
  avatar: string;
  ntrpLevel: string;
  location: string;
  bio?: string;
  isPro?: boolean;
  createdAt: string;
  updatedAt?: string;
}

export interface UserProfile extends User {
  stats: UserStats;
  followingCount: number;
  followersCount: number;
  friendsCount: number;
  weekStreak: number;
  subscriptionPlan: SubscriptionPlan | null;
}

export interface UserStats {
  totalSessions: number;
  activeDays: number;
  winRate: number;
}

export interface SocialRelation {
  id: string;
  userId: string;
  targetUserId: string;
  type: 'following' | 'follower' | 'friend';
  status: 'active' | 'pending';
  createdAt: string;
}

// --- Social Feed ---

export interface FeedUser {
  name: string;
  level: string;
  avatar: string;
}

export interface FeedPost {
  id?: string;
  user: FeedUser;
  content: string;
  image: string;
  likes: number;
  comments: number;
  time: string;
}

export interface SocialPost {
  id: string;
  userId: string;
  content: string;
  mediaUrl?: string;
  mediaType?: 'image' | 'video';
  likes: number;
  comments: number;
  createdAt: string;
}

// --- Events / Activities ---

export type EventType = 'SINGLE' | 'DOUBLES' | 'TRAINING';
export type EventStatus = 'Active' | 'Completed' | 'Cancelled' | 'Pending' | 'Confirmed';
export type SortOption = 'FOR_YOU' | 'NEARBY' | 'THIS_WEEK';

export interface EventOrganizer {
  name: string;
  avatar: string;
}

export interface TennisEvent {
  id: number;
  title: string;
  location: string;
  time: string;
  level: string;
  spots: string;
  organizer: EventOrganizer;
  matchScore: number;
  type: EventType;
  distance: number;
  timestamp: number;
}

export interface MyEvent {
  id: number;
  title: string;
  status: EventStatus;
  time: string;
  participants?: string;
  organizer?: string;
}

export interface CreateEventFormData {
  title: string;
  type: string;
  location: string;
  date: string;
  time: string;
  level: string;
  spots: string;
  description: string;
}

export interface SortOptionConfig {
  id: string;
  label: string;
}

// --- Analysis & Gallery ---

export interface GalleryVideo {
  id: string;
  time: string;
  totalClips: number;
  longestRally: number;
  over5Rallies: number;
  perfectSwings: number;
  thumbnail: string;
}

export interface GalleryVideoGroup {
  date: string;
  videos: GalleryVideo[];
}

export interface GalleryPic {
  id: string;
  time: string;
  title: string;
  thumbnail: string;
}

export interface GalleryPicGroup {
  date: string;
  pics: GalleryPic[];
}

// --- Sessions & Data ---

export interface SessionCardData {
  id?: string;
  date: string;
  type: string;
  duration: string;
  score: number;
  image: string;
}

export interface WeeklyChartDataPoint {
  day: string;
  swings: number;
  perfectPercentage: number;
  shotStability: number | null;
  footworkStability: number | null;
}

export interface SwingSummaryItem {
  name: string;
  value: number;
  color: string;
}

export interface ServeDetailItem {
  label: string;
  value: number;
  color: string;
}

export interface RallyData {
  longestRally: number;
  longestRallyDate: string;
  longestRunningDistance: string;
  longestRunningDistanceDate: string;
  over5Shots: number;
  over5ShotsDate: string;
}

export interface DataRangeConfig {
  title: string;
  location: string;
  chartData: WeeklyChartDataPoint[];
  summary: SwingSummaryItem[];
  totalSwings: number;
  totalDuration: string;
  totalCalories: string;
  avgHeartRate: string;
  maxHeartRate: string;
  serveDetails: ServeDetailItem[];
  rallyData: RallyData;
}

export type DataRange = 'week' | 'month' | 'year';

// --- Media Feed ---

export interface PlayerInfo {
  name: string;
  initials: string;
  isPro: boolean;
  distance: string;
  calories: string;
  shots: number;
}

export interface MediaClip {
  id: string;
  title: string;
  subtitle: string;
  count: string;
  thumbnail: string;
  isMain?: boolean;
  likes?: number;
  comments?: number;
  icon?: string;
}

export interface MediaPhoto {
  id: string;
  url: string;
}

export interface MediaSession {
  id: string;
  date: string;
  duration: string;
  type: string;
  player1: PlayerInfo;
  clips: MediaClip[];
  photos?: MediaPhoto[];
}

// --- AI Companion ---

export type AIMessageRole = 'ai' | 'user';

export interface AIMessage {
  role: AIMessageRole;
  content: string;
  timestamp?: string;
}

export interface AIConversation {
  id: string;
  messages: AIMessage[];
  createdAt: string;
}

// --- Notifications ---

export type NotificationCategory = 'system' | 'activity' | 'personal';

export interface Notification {
  id: string;
  category: NotificationCategory;
  title: string;
  content: string;
  isRead: boolean;
  createdAt: string;
}

// --- Subscription ---

export type SubscriptionStatus = 'active' | 'cancelled' | 'expired' | 'trial';
export type SubscriptionTier = 'free' | 'pro';

export interface SubscriptionPlan {
  id: string;
  tier: SubscriptionTier;
  status: SubscriptionStatus;
  price: number;
  billingCycle: 'monthly' | 'yearly';
  nextBillingDate: string;
  paymentMethod: PaymentMethod;
}

export interface PaymentMethod {
  type: 'card' | 'apple_pay';
  last4: string;
}

// --- Map ---

export type MapModalData =
  | { type: 'explore' }
  | { type: 'route'; event: TennisEvent };

export type ProfileModalType =
  | 'following'
  | 'followers'
  | 'friends'
  | 'search'
  | 'messages'
  | 'settings'
  | null;

export type ActivityModalType = 'search' | 'messages' | null;

// --- Video Player ---

export interface ActiveVideo {
  url: string;
  title: string;
}

// --- Navigation ---
// Note: NavItem and ActionItemData use React.ReactNode for icon props
// These interfaces are used in component files where React is already imported

export interface NavItemProps {
  href: string;
  icon: React.ReactNode;
  isActive: boolean;
  label: string;
}

// --- Action Items ---

export interface ActionItemProps {
  icon: React.ReactNode;
  label: string;
  badge?: string;
}

// --- Training Report ---

export interface ReportMetrics {
  duration: string;
  swings: number;
  calories: string;
  distance: string;
}

export interface ReportPerformance {
  avgSpeed: string;
  maxSpeed: string;
  sweetSpot: string;
  consistency: string;
}

export interface ShotDistributionItem {
  name: string;
  value: number;
  color: string;
}

export interface TimeSeriesPoint {
  time: string;
  value: number;
}

export interface ReportInsight {
  title: string;
  description: string;
  iconType: string;
  bgColor: string;
}

export interface TrainingReport {
  date: string;
  location: string;
  type: string;
  score: number;
  metrics: ReportMetrics;
  performance: ReportPerformance;
  shotDistribution: ShotDistributionItem[];
  speedData: TimeSeriesPoint[];
  insights: ReportInsight[];
}

export interface PostureMetrics {
  swings: number;
  percentage: string;
  balance: string;
  rotation: string;
  followThrough: string;
  kneeBend: string;
  postureDistribution: ShotDistributionItem[];
}

export interface PostureReport {
  date: string;
  location: string;
  type: string;
  score: number;
  metrics: ReportMetrics;
  performance: {
    forehand: PostureMetrics;
    backhand: PostureMetrics;
  };
  stabilityData: TimeSeriesPoint[];
  insights: ReportInsight[];
}

// --- Weekly Overview ---

export interface WeeklyOverview {
  totalSwings: number;
  percentileBeat: number;
  duration: string;
  distance: string;
  calories: string;
}

export interface AIInsight {
  id: string;
  title: string;
  description: string;
  improvementPercent: number;
}

// --- Profile Social ---

export interface SocialUser {
  id: string;
  name: string;
  avatar: string;
  ntrpLevel: string;
}

export interface ActivityCalendarData {
  weekStreak: number;
  activeDayIndices: number[];
}
