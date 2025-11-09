# EduConnect - Database Setup & Deployment Guide

## 🗄️ Database Schema Overview

The EduConnect platform uses Supabase (PostgreSQL) with comprehensive tables, Row Level Security (RLS), real-time subscriptions, and Edge Functions.

### **Tables Created:**

1. **profiles** - User profiles extending Supabase auth
2. **classrooms** - Virtual classrooms
3. **classroom_participants** - Users enrolled in classrooms
4. **assignments** - Teacher-created assignments
5. **submissions** - Student assignment submissions
6. **resources** - Educational files and materials
7. **notifications** - In-app notifications
8. **activity_log** - User activity tracking
9. **live_sessions** - Live class sessions
10. **session_participants** - Live session attendees
11. **chat_messages** - Classroom and session chat
12. **grades** - Student performance tracking
13. **announcements** - Classroom announcements

---

## 📋 Prerequisites

1. **Supabase Account:** Create at https://supabase.com
2. **Supabase CLI:** Install with `npm install -g supabase`
3. **PostgreSQL Client** (optional): For manual queries

---

## 🚀 Setup Instructions

### Step 1: Create Supabase Project

1. Go to https://supabase.com/dashboard
2. Click "New Project"
3. Fill in project details:
   - Name: `EduConnect`
   - Database Password: (save this!)
   - Region: Choose closest to your users
4. Wait for project to be ready (~2 minutes)

### Step 2: Get Project Credentials

From your Supabase project dashboard:

1. Go to **Settings** → **API**
2. Copy these values:

   ```
   Project URL: https://xxxxx.supabase.co
   Anon (public) Key: eyJhbGci...
   Service Role Key: eyJhbGci... (keep secret!)
   ```

3. Update your `.env` file:
   ```bash
   VITE_SUPABASE_URL=https://your-project.supabase.co
   VITE_SUPABASE_ANON_KEY=your-anon-key-here
   ```

### Step 3: Apply Database Migrations

#### Option A: Using Supabase Dashboard (Easiest)

1. Go to **SQL Editor** in Supabase Dashboard
2. Click "New Query"
3. Copy content from `supabase/migrations/20240120000000_comprehensive_schema.sql`
4. Paste and click "Run"
5. Wait for completion
6. Repeat for `supabase/migrations/20240120000001_rls_policies.sql`

#### Option B: Using Supabase CLI

```bash
# Link to your project
supabase link --project-ref your-project-ref

# Push migrations
supabase db push

# Or apply manually
supabase db reset
```

### Step 4: Verify Installation

Run this query in SQL Editor to verify all tables exist:

```sql
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;
```

You should see all 13 tables listed.

### Step 5: Enable Real-time

1. Go to **Database** → **Replication**
2. Enable replication for these tables:
   - `classrooms`
   - `classroom_participants`
   - `assignments`
   - `submissions`
   - `notifications`
   - `live_sessions`
   - `session_participants`
   - `chat_messages`

### Step 6: Deploy Edge Functions (Optional)

```bash
# Login to Supabase
supabase login

# Deploy send-notification function
supabase functions deploy send-notification

# Deploy calculate-analytics function
supabase functions deploy calculate-analytics
```

---

## 🔒 Row Level Security (RLS)

All tables have RLS enabled with policies:

### Key RLS Policies:

**Profiles:**

- ✅ Users can view all profiles
- ✅ Users can only update their own profile

**Classrooms:**

- ✅ Anyone can view active classrooms
- ✅ Teachers can create/update/delete their classrooms

**Assignments:**

- ✅ Students see published assignments in their classrooms
- ✅ Teachers manage assignments in their classrooms

**Submissions:**

- ✅ Students can submit and view their own submissions
- ✅ Teachers can view/grade all submissions in their classrooms

**Resources:**

- ✅ Public resources viewable by all
- ✅ Classroom resources viewable by members
- ✅ Uploaders can manage their resources

**Notifications:**

- ✅ Users can only view/update/delete their own notifications

---

## 🔄 Real-time Subscriptions

The platform uses Supabase Real-time for instant updates:

### Available Subscriptions:

```typescript
import { realtimeManager } from '@/lib/realtime';

// Subscribe to classroom updates
realtimeManager.subscribeToClassroom(classroomId, (payload) => {
  console.log('Classroom updated:', payload);
});

// Subscribe to notifications
realtimeManager.subscribeToNotifications(userId, (payload) => {
  console.log('New notification:', payload);
});

// Subscribe to chat messages
realtimeManager.subscribeToChat({ classroomId }, (payload) => {
  console.log('New message:', payload);
});

// Subscribe to live session
realtimeManager.subscribeToLiveSession(sessionId, (payload) => {
  console.log('Session updated:', payload);
});

// Cleanup when component unmounts
realtimeManager.unsubscribeAll();
```

---

## ⚡ Edge Functions

### 1. Send Notification Function

**Endpoint:** `https://your-project.supabase.co/functions/v1/send-notification`

**Usage:**

```typescript
const { data } = await supabase.functions.invoke('send-notification', {
  body: {
    user_ids: ['user-uuid-1', 'user-uuid-2'],
    type: 'assignment',
    title: 'New Assignment Posted',
    message: 'Check out the new math assignment',
    data: { assignment_id: 'xxx' },
    action_url: '/assignments/xxx',
    send_email: false,
    send_push: false,
  },
});
```

### 2. Calculate Analytics Function

**Endpoint:** `https://your-project.supabase.co/functions/v1/calculate-analytics`

**Usage:**

```typescript
// Student analytics
const { data } = await supabase.functions.invoke('calculate-analytics', {
  body: {
    type: 'student',
    id: 'student-uuid',
    start_date: '2024-01-01',
    end_date: '2024-12-31',
  },
});

// Classroom analytics
const { data } = await supabase.functions.invoke('calculate-analytics', {
  body: {
    type: 'classroom',
    id: 'classroom-uuid',
  },
});
```

---

## 🧪 Testing the Database

### Create Test User

```sql
-- Insert test profile (after creating user in auth)
INSERT INTO public.profiles (id, email, full_name, role, grade_level)
VALUES (
  'user-uuid-from-auth',
  'test@example.com',
  'Test User',
  'student',
  '10'
);
```

### Create Test Classroom

```sql
INSERT INTO public.classrooms (name, subject, description, teacher_id, grade_level)
VALUES (
  'Mathematics 101',
  'Mathematics',
  'Introduction to Algebra',
  'teacher-uuid',
  '10'
);
```

### Add Participant

```sql
INSERT INTO public.classroom_participants (classroom_id, user_id, role)
VALUES (
  'classroom-uuid',
  'student-uuid',
  'student'
);
```

### Create Test Assignment

```sql
INSERT INTO public.assignments (
  classroom_id,
  title,
  description,
  due_date,
  total_points,
  status,
  created_by
)
VALUES (
  'classroom-uuid',
  'Chapter 5 Homework',
  'Complete exercises 1-10',
  NOW() + INTERVAL '7 days',
  100,
  'published',
  'teacher-uuid'
);
```

---

## 📊 Database Performance

### Indexes Created:

All critical columns have indexes for optimal query performance:

- Email lookups
- Classroom filtering
- Assignment queries by classroom/status
- Submission lookups
- Notification queries
- Real-time subscription filters

### Query Optimization Tips:

1. **Use select()** to fetch only needed columns
2. **Use filters** (eq, in, gte, lte) instead of fetching all data
3. **Use count** with `head: true` for counting without data
4. **Use pagination** for large datasets with `range()`

Example:

```typescript
// Good - Efficient query
const { data } = await supabase
  .from('assignments')
  .select('id, title, due_date')
  .eq('classroom_id', classroomId)
  .eq('status', 'published')
  .order('due_date', { ascending: true })
  .limit(10);

// Bad - Fetches everything
const { data } = await supabase.from('assignments').select('*');
```

---

## 🔐 Security Best Practices

1. **Never expose Service Role Key** in frontend
2. **Use RLS policies** - Never disable RLS on tables
3. **Validate user input** before database operations
4. **Use parameterized queries** via Supabase client
5. **Enable MFA** on Supabase dashboard account
6. **Rotate keys** periodically
7. **Monitor logs** for suspicious activity

---

## 🚨 Troubleshooting

### Issue: "JWT expired" or "Invalid JWT"

**Solution:** User session expired. Call `supabase.auth.signOut()` and re-login.

### Issue: "Row level security policy violation"

**Solution:** Check if user has permission. Review RLS policies in Database → Policies.

### Issue: "Column does not exist"

**Solution:** Migrations not applied. Re-run migrations.

### Issue: "Real-time not working"

**Solution:**

1. Check if table replication is enabled
2. Verify channel subscription in code
3. Check browser console for connection errors

### Issue: "Foreign key constraint violation"

**Solution:** Ensure referenced records exist before inserting.

---

## 📈 Monitoring & Maintenance

### Database Monitoring:

1. Go to **Database** → **Logs** for query logs
2. Check **Database** → **Usage** for statistics
3. Review **Database** → **Backups** (automatic daily)

### Manual Backup:

```bash
# Export entire database
pg_dump -h db.your-project.supabase.co -U postgres -W > backup.sql

# Import backup
psql -h db.your-project.supabase.co -U postgres -W -d postgres < backup.sql
```

### Performance Monitoring:

```sql
-- Check slow queries
SELECT query, mean_exec_time, calls
FROM pg_stat_statements
ORDER BY mean_exec_time DESC
LIMIT 10;

-- Check table sizes
SELECT
  schemaname,
  tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
```

---

## ✅ Pre-Production Checklist

- [ ] All migrations applied successfully
- [ ] RLS policies tested for all user roles
- [ ] Real-time subscriptions working
- [ ] Edge Functions deployed
- [ ] Test data created and verified
- [ ] Backup strategy configured
- [ ] Environment variables set in production
- [ ] Database connection limits configured
- [ ] Monitoring and alerts set up
- [ ] Security audit completed

---

## 📞 Support

- **Supabase Docs:** https://supabase.com/docs
- **Community Discord:** https://discord.supabase.com
- **GitHub Issues:** https://github.com/anthropics/claude-code/issues

---

**Database is now ready for production use! 🎉**

Next steps:

1. Test all CRUD operations
2. Verify real-time subscriptions
3. Deploy to production
4. Monitor performance
