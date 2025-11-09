/**
 * Real-time Subscriptions Manager
 * Handles Supabase real-time subscriptions for live updates
 */

import { supabase } from './supabase';

import type { RealtimeChannel } from '@supabase/supabase-js';

type SubscriptionCallback = (payload: unknown) => void;

class RealtimeManager {
  private channels: Map<string, RealtimeChannel> = new Map();

  /**
   * Subscribe to classroom updates
   */
  subscribeToClassroom(classroomId: string, callback: SubscriptionCallback) {
    const channelName = `classroom:${classroomId}`;

    if (this.channels.has(channelName)) {
      return this.channels.get(channelName)!;
    }

    const channel = supabase
      .channel(channelName)
      .on(
        'postgres_changes',
        {
          event: '*',
          schema: 'public',
          table: 'classrooms',
          filter: `id=eq.${classroomId}`,
        },
        callback
      )
      .on(
        'postgres_changes',
        {
          event: '*',
          schema: 'public',
          table: 'classroom_participants',
          filter: `classroom_id=eq.${classroomId}`,
        },
        callback
      )
      .subscribe();

    this.channels.set(channelName, channel);
    return channel;
  }

  /**
   * Subscribe to assignment updates
   */
  subscribeToAssignments(classroomId: string, callback: SubscriptionCallback) {
    const channelName = `assignments:${classroomId}`;

    if (this.channels.has(channelName)) {
      return this.channels.get(channelName)!;
    }

    const channel = supabase
      .channel(channelName)
      .on(
        'postgres_changes',
        {
          event: '*',
          schema: 'public',
          table: 'assignments',
          filter: `classroom_id=eq.${classroomId}`,
        },
        callback
      )
      .subscribe();

    this.channels.set(channelName, channel);
    return channel;
  }

  /**
   * Subscribe to submission updates for an assignment
   */
  subscribeToSubmissions(assignmentId: string, callback: SubscriptionCallback) {
    const channelName = `submissions:${assignmentId}`;

    if (this.channels.has(channelName)) {
      return this.channels.get(channelName)!;
    }

    const channel = supabase
      .channel(channelName)
      .on(
        'postgres_changes',
        {
          event: '*',
          schema: 'public',
          table: 'submissions',
          filter: `assignment_id=eq.${assignmentId}`,
        },
        callback
      )
      .subscribe();

    this.channels.set(channelName, channel);
    return channel;
  }

  /**
   * Subscribe to notifications for current user
   */
  subscribeToNotifications(userId: string, callback: SubscriptionCallback) {
    const channelName = `notifications:${userId}`;

    if (this.channels.has(channelName)) {
      return this.channels.get(channelName)!;
    }

    const channel = supabase
      .channel(channelName)
      .on(
        'postgres_changes',
        {
          event: 'INSERT',
          schema: 'public',
          table: 'notifications',
          filter: `user_id=eq.${userId}`,
        },
        callback
      )
      .subscribe();

    this.channels.set(channelName, channel);
    return channel;
  }

  /**
   * Subscribe to live session updates
   */
  subscribeToLiveSession(sessionId: string, callback: SubscriptionCallback) {
    const channelName = `live-session:${sessionId}`;

    if (this.channels.has(channelName)) {
      return this.channels.get(channelName)!;
    }

    const channel = supabase
      .channel(channelName)
      .on(
        'postgres_changes',
        {
          event: '*',
          schema: 'public',
          table: 'live_sessions',
          filter: `id=eq.${sessionId}`,
        },
        callback
      )
      .on(
        'postgres_changes',
        {
          event: '*',
          schema: 'public',
          table: 'session_participants',
          filter: `session_id=eq.${sessionId}`,
        },
        callback
      )
      .subscribe();

    this.channels.set(channelName, channel);
    return channel;
  }

  /**
   * Subscribe to chat messages
   */
  subscribeToChat(
    context: { classroomId?: string; sessionId?: string },
    callback: SubscriptionCallback
  ) {
    const channelName = context.classroomId
      ? `chat:classroom:${context.classroomId}`
      : `chat:session:${context.sessionId}`;

    if (this.channels.has(channelName)) {
      return this.channels.get(channelName)!;
    }

    const filter = context.classroomId
      ? `classroom_id=eq.${context.classroomId}`
      : `session_id=eq.${context.sessionId}`;

    const channel = supabase
      .channel(channelName)
      .on(
        'postgres_changes',
        {
          event: 'INSERT',
          schema: 'public',
          table: 'chat_messages',
          filter,
        },
        callback
      )
      .subscribe();

    this.channels.set(channelName, channel);
    return channel;
  }

  /**
   * Subscribe to presence (who's online in a classroom/session)
   */
  subscribeToPresence(roomId: string, userId: string) {
    const channelName = `presence:${roomId}`;

    if (this.channels.has(channelName)) {
      return this.channels.get(channelName)!;
    }

    const channel = supabase.channel(channelName, {
      config: {
        presence: {
          key: userId,
        },
      },
    });

    this.channels.set(channelName, channel);
    return channel;
  }

  /**
   * Unsubscribe from a channel
   */
  unsubscribe(channelName: string) {
    const channel = this.channels.get(channelName);
    if (channel) {
      supabase.removeChannel(channel);
      this.channels.delete(channelName);
    }
  }

  /**
   * Unsubscribe from all channels
   */
  unsubscribeAll() {
    this.channels.forEach((channel) => {
      supabase.removeChannel(channel);
    });
    this.channels.clear();
  }

  /**
   * Get active channel count
   */
  getActiveChannelCount() {
    return this.channels.size;
  }

  /**
   * Get all active channel names
   */
  getActiveChannels() {
    return Array.from(this.channels.keys());
  }
}

export const realtimeManager = new RealtimeManager();
export default realtimeManager;
