# Real-time Integration Guide

## 🔄 Real-time Features Overview

EduConnect uses Supabase Real-time for instant updates across the platform:

- ✅ Live classroom participant tracking
- ✅ Instant assignment notifications
- ✅ Real-time chat messages
- ✅ Live session presence
- ✅ Instant grade updates
- ✅ Real-time notifications

---

## 📦 Files Created

### Core Files:

1. **`src/lib/realtime.ts`** - Real-time manager utility
2. **`supabase/migrations/20240120000000_comprehensive_schema.sql`** - All tables with triggers
3. **`supabase/migrations/20240120000001_rls_policies.sql`** - Security policies
4. **`supabase/functions/send-notification/index.ts`** - Edge Function for notifications
5. **`supabase/functions/calculate-analytics/index.ts`** - Edge Function for analytics

---

## 🚀 Quick Start

### 1. Import Real-time Manager

```typescript
import { realtimeManager } from '@/lib/realtime';
```

### 2. Subscribe to Updates

```typescript
useEffect(() => {
  if (!classroomId) return;

  // Subscribe to classroom updates
  const channel = realtimeManager.subscribeToClassroom(classroomId, (payload) => {
    console.log('Change detected:', payload);
    // Refetch data or update state
    dispatch(fetchClassroomById(classroomId));
  });

  // Cleanup on unmount
  return () => {
    realtimeManager.unsubscribe(`classroom:${classroomId}`);
  };
}, [classroomId]);
```

---

## 💡 Usage Examples

### Example 1: Live Classroom Updates

```typescript
import { useEffect } from 'react';
import { realtimeManager } from '@/lib/realtime';
import { useAppDispatch } from '@/store';
import { fetchClassroomParticipants } from '@/store/slices/classroomSlice';

function ClassroomDetail({ classroomId }: { classroomId: string }) {
  const dispatch = useAppDispatch();

  useEffect(() => {
    const channel = realtimeManager.subscribeToClassroom(
      classroomId,
      (payload) => {
        console.log('Classroom updated:', payload);

        // Refresh participant list when someone joins/leaves
        if (payload.table === 'classroom_participants') {
          dispatch(fetchClassroomParticipants(classroomId));
        }
      }
    );

    return () => {
      realtimeManager.unsubscribe(`classroom:${classroomId}`);
    };
  }, [classroomId, dispatch]);

  return <div>Classroom Detail</div>;
}
```

### Example 2: Real-time Notifications

```typescript
import { useEffect, useState } from 'react';
import { realtimeManager } from '@/lib/realtime';
import { useAppSelector } from '@/store';

function NotificationBell() {
  const { user } = useAppSelector((state) => state.auth);
  const [unreadCount, setUnreadCount] = useState(0);

  useEffect(() => {
    if (!user?.id) return;

    // Subscribe to new notifications
    const channel = realtimeManager.subscribeToNotifications(
      user.id,
      (payload) => {
        console.log('New notification:', payload);

        // Show toast or update count
        setUnreadCount((prev) => prev + 1);

        // Optional: Show browser notification
        if (Notification.permission === 'granted') {
          new Notification(payload.new.title, {
            body: payload.new.message,
          });
        }
      }
    );

    return () => {
      realtimeManager.unsubscribe(`notifications:${user.id}`);
    };
  }, [user?.id]);

  return (
    <button className="relative">
      <BellIcon />
      {unreadCount > 0 && (
        <span className="absolute -right-1 -top-1 flex h-5 w-5 items-center justify-center rounded-full bg-red-500 text-xs text-white">
          {unreadCount}
        </span>
      )}
    </button>
  );
}
```

### Example 3: Live Chat

```typescript
import { useEffect, useState } from 'react';
import { realtimeManager } from '@/lib/realtime';
import { supabase } from '@/lib/supabase';

function LiveChat({ classroomId }: { classroomId: string }) {
  const [messages, setMessages] = useState([]);
  const [newMessage, setNewMessage] = useState('');

  useEffect(() => {
    // Fetch existing messages
    const fetchMessages = async () => {
      const { data } = await supabase
        .from('chat_messages')
        .select('*, user:users(email)')
        .eq('classroom_id', classroomId)
        .order('created_at', { ascending: true });

      setMessages(data || []);
    };

    fetchMessages();

    // Subscribe to new messages
    const channel = realtimeManager.subscribeToChat(
      { classroomId },
      (payload) => {
        if (payload.eventType === 'INSERT') {
          setMessages((prev) => [...prev, payload.new]);
        }
      }
    );

    return () => {
      realtimeManager.unsubscribe(`chat:classroom:${classroomId}`);
    };
  }, [classroomId]);

  const sendMessage = async () => {
    const { data } = await supabase
      .from('chat_messages')
      .insert({
        classroom_id: classroomId,
        message: newMessage,
        user_id: user.id,
      })
      .select()
      .single();

    setNewMessage('');
    // Real-time subscription will update messages automatically
  };

  return (
    <div className="flex flex-col">
      <div className="flex-1 overflow-y-auto">
        {messages.map((msg) => (
          <div key={msg.id}>
            <strong>{msg.user.email}:</strong> {msg.message}
          </div>
        ))}
      </div>
      <div className="flex">
        <input
          value={newMessage}
          onChange={(e) => setNewMessage(e.target.value)}
          placeholder="Type a message..."
        />
        <button onClick={sendMessage}>Send</button>
      </div>
    </div>
  );
}
```

### Example 4: Presence Tracking (Who's Online)

```typescript
import { useEffect, useState } from 'react';
import { realtimeManager } from '@/lib/realtime';

function OnlineUsers({ sessionId, userId }: Props) {
  const [onlineUsers, setOnlineUsers] = useState([]);

  useEffect(() => {
    const channel = realtimeManager.subscribeToPresence(sessionId, userId);

    channel
      .on('presence', { event: 'sync' }, () => {
        const state = channel.presenceState();
        const users = Object.keys(state);
        setOnlineUsers(users);
      })
      .on('presence', { event: 'join' }, ({ key }) => {
        console.log('User joined:', key);
      })
      .on('presence', { event: 'leave' }, ({ key }) => {
        console.log('User left:', key);
      })
      .subscribe(async (status) => {
        if (status === 'SUBSCRIBED') {
          await channel.track({
            user_id: userId,
            online_at: new Date().toISOString(),
          });
        }
      });

    return () => {
      channel.untrack();
      realtimeManager.unsubscribe(`presence:${sessionId}`);
    };
  }, [sessionId, userId]);

  return (
    <div>
      <h3>Online Users ({onlineUsers.length})</h3>
      <ul>
        {onlineUsers.map((user) => (
          <li key={user}>{user}</li>
        ))}
      </ul>
    </div>
  );
}
```

### Example 5: Assignment Submission Real-time Updates

```typescript
import { useEffect } from 'react';
import { realtimeManager } from '@/lib/realtime';
import { useAppDispatch } from '@/store';
import { fetchSubmissions } from '@/store/slices/assignmentSlice';

function TeacherAssignmentView({ assignmentId }: Props) {
  const dispatch = useAppDispatch();

  useEffect(() => {
    // Subscribe to new submissions
    const channel = realtimeManager.subscribeToSubmissions(
      assignmentId,
      (payload) => {
        console.log('Submission event:', payload);

        if (payload.eventType === 'INSERT') {
          // New submission received
          console.log('New submission from:', payload.new.student_id);

          // Show notification
          showToast('New submission received!');

          // Refresh submissions list
          dispatch(fetchSubmissions(assignmentId));
        } else if (payload.eventType === 'UPDATE') {
          // Submission updated (re-submitted)
          dispatch(fetchSubmissions(assignmentId));
        }
      }
    );

    return () => {
      realtimeManager.unsubscribe(`submissions:${assignmentId}`);
    };
  }, [assignmentId, dispatch]);

  return <div>Assignment Submissions</div>;
}
```

---

## 🎯 Best Practices

### 1. Clean Up Subscriptions

Always unsubscribe when component unmounts:

```typescript
useEffect(() => {
  const channel = realtimeManager.subscribeToClassroom(id, callback);

  return () => {
    realtimeManager.unsubscribe(`classroom:${id}`);
  };
}, [id]);
```

### 2. Handle Connection States

```typescript
channel.subscribe((status) => {
  if (status === 'SUBSCRIBED') {
    console.log('Connected to real-time');
  } else if (status === 'CHANNEL_ERROR') {
    console.error('Real-time connection error');
  }
});
```

### 3. Debounce Updates

For frequent updates, use debouncing:

```typescript
import { debounce } from 'lodash';

const debouncedRefetch = debounce(() => {
  dispatch(fetchData());
}, 500);

realtimeManager.subscribeToClassroom(id, () => {
  debouncedRefetch();
});
```

### 4. Use Optimistic Updates

Update UI immediately, then sync with database:

```typescript
const sendMessage = async (message) => {
  // Optimistic update
  setMessages((prev) => [...prev, { id: 'temp', message, sending: true }]);

  // Save to database
  const { data } = await supabase.from('chat_messages').insert({ message });

  // Real-time will sync final message
};
```

### 5. Monitor Active Channels

```typescript
// Check active subscriptions
console.log('Active channels:', realtimeManager.getActiveChannelCount());
console.log('Channel names:', realtimeManager.getActiveChannels());

// Cleanup all when navigating away
realtimeManager.unsubscribeAll();
```

---

## 🔧 Troubleshooting

### Issue: Real-time not receiving updates

**Solutions:**

1. Check table replication is enabled in Supabase Dashboard
2. Verify RLS policies allow read access
3. Check browser console for connection errors
4. Ensure filters match inserted data

### Issue: Too many subscriptions

**Solution:** Unsubscribe from unused channels:

```typescript
realtimeManager.unsubscribeAll();
```

### Issue: Duplicate messages

**Solution:** Check for multiple subscriptions:

```typescript
// Good - Subscribe once
useEffect(() => {
  const channel = realtimeManager.subscribeToChat(...);
  return () => realtimeManager.unsubscribe(...);
}, [classroomId]); // Only re-subscribe when ID changes

// Bad - Subscribe every render
realtimeManager.subscribeToChat(...); // Missing cleanup!
```

---

## 📊 Performance Tips

1. **Subscribe only to needed tables** - Don't subscribe to everything
2. **Use specific filters** - Filter by ID to reduce bandwidth
3. **Debounce rapid updates** - Prevent excessive re-renders
4. **Unsubscribe when not needed** - Clean up on unmount
5. **Use optimistic updates** - Better UX, less waiting

---

## 🔐 Security Notes

- Real-time respects RLS policies
- Users only receive updates they have permission to see
- Filter subscriptions by user-specific data
- Never trust client-side data - validate on server

---

**Real-time integration is now complete! 🚀**

All components can now receive instant updates from the database.
