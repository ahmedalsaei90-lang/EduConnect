-- Forum Categories Table
CREATE TABLE forum_categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  description TEXT,
  icon TEXT,
  color TEXT,
  sort_order INTEGER DEFAULT 0,
  is_private BOOLEAN DEFAULT FALSE,
  parent_id UUID REFERENCES forum_categories(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  
  -- Permissions (JSONB for flexible permission structure)
  permissions JSONB NOT NULL DEFAULT '{}',
  
  -- Indexes
  CONSTRAINT forum_categories_name_unique UNIQUE (name, parent_id)
);

-- Forums Table
CREATE TABLE forums (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  category_id UUID NOT NULL REFERENCES forum_categories(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT,
  type TEXT NOT NULL CHECK (type IN ('general', 'announcement', 'question', 'discussion', 'assignment', 'resource', 'course', 'private')),
  is_locked BOOLEAN DEFAULT FALSE,
  is_pinned BOOLEAN DEFAULT FALSE,
  is_private BOOLEAN DEFAULT FALSE,
  created_by UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  last_post_at TIMESTAMP WITH TIME ZONE,
  last_post_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  thread_count INTEGER DEFAULT 0,
  post_count INTEGER DEFAULT 0,
  view_count INTEGER DEFAULT 0,
  tags TEXT[] DEFAULT '{}',
  
  -- Settings (JSONB for flexible settings)
  settings JSONB NOT NULL DEFAULT '{}',
  permissions JSONB NOT NULL DEFAULT '{}',
  
  -- Indexes
  CONSTRAINT forums_title_unique UNIQUE (title, category_id)
);

-- Forum Threads Table
CREATE TABLE forum_threads (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  forum_id UUID NOT NULL REFERENCES forums(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  content_format TEXT DEFAULT 'rich_text' CHECK (content_format IN ('plain_text', 'markdown', 'html', 'rich_text')),
  created_by UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  last_post_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  last_post_by UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  is_pinned BOOLEAN DEFAULT FALSE,
  is_locked BOOLEAN DEFAULT FALSE,
  is_deleted BOOLEAN DEFAULT FALSE,
  view_count INTEGER DEFAULT 0,
  reply_count INTEGER DEFAULT 0,
  like_count INTEGER DEFAULT 0,
  tags TEXT[] DEFAULT '{}',
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'resolved', 'closed', 'archived')),
  moderation_status TEXT DEFAULT 'approved' CHECK (moderation_status IN ('approved', 'pending', 'rejected', 'flagged', 'under_review')),
  
  -- AI Analysis (JSONB for AI moderation results)
  ai_analysis JSONB,
  
  -- Indexes
  CONSTRAINT forum_threads_title_forum_unique UNIQUE (title, forum_id)
);

-- Forum Posts Table
CREATE TABLE forum_posts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  thread_id UUID NOT NULL REFERENCES forum_threads(id) ON DELETE CASCADE,
  parent_id UUID REFERENCES forum_posts(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  content_format TEXT DEFAULT 'rich_text' CHECK (content_format IN ('plain_text', 'markdown', 'html', 'rich_text')),
  created_by UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  is_deleted BOOLEAN DEFAULT FALSE,
  like_count INTEGER DEFAULT 0,
  reply_count INTEGER DEFAULT 0,
  moderation_status TEXT DEFAULT 'approved' CHECK (moderation_status IN ('approved', 'pending', 'rejected', 'flagged', 'under_review')),
  
  -- AI Analysis (JSONB for AI moderation results)
  ai_analysis JSONB,
  
  -- Indexes
  CONSTRAINT forum_posts_thread_parent_unique UNIQUE (thread_id, parent_id, created_by, created_at)
);

-- Forum Attachments Table
CREATE TABLE forum_attachments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  type TEXT NOT NULL CHECK (type IN ('image', 'video', 'audio', 'document', 'archive', 'other')),
  url TEXT NOT NULL,
  size INTEGER NOT NULL,
  thumbnail_url TEXT,
  metadata JSONB,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_by UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE
);

-- Forum Mentions Table
CREATE TABLE forum_mentions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  username TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  is_read BOOLEAN DEFAULT FALSE,
  thread_id UUID REFERENCES forum_threads(id) ON DELETE CASCADE,
  post_id UUID REFERENCES forum_posts(id) ON DELETE CASCADE,
  created_by UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  
  -- Ensure mention is either in thread or post, not both
  CONSTRAINT forum_mentions_target_check CHECK (
    (thread_id IS NOT NULL AND post_id IS NULL) OR 
    (thread_id IS NULL AND post_id IS NOT NULL)
  )
);

-- Forum Reactions Table
CREATE TABLE forum_reactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  emoji TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  thread_id UUID REFERENCES forum_threads(id) ON DELETE CASCADE,
  post_id UUID REFERENCES forum_posts(id) ON DELETE CASCADE,
  
  -- Ensure reaction is either on thread or post, not both
  CONSTRAINT forum_reactions_target_check CHECK (
    (thread_id IS NOT NULL AND post_id IS NULL) OR 
    (thread_id IS NULL AND post_id IS NOT NULL)
  ),
  
  -- Unique constraint to prevent duplicate reactions
  CONSTRAINT forum_reactions_unique UNIQUE (user_id, emoji, thread_id, post_id)
);

-- Forum Quotes Table
CREATE TABLE forum_quotes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  post_id UUID NOT NULL REFERENCES forum_posts(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  author_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  author_name TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_by UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE
);

-- Forum Polls Table
CREATE TABLE forum_polls (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  thread_id UUID NOT NULL REFERENCES forum_threads(id) ON DELETE CASCADE,
  question TEXT NOT NULL,
  is_multiple_choice BOOLEAN DEFAULT FALSE,
  is_anonymous BOOLEAN DEFAULT FALSE,
  ends_at TIMESTAMP WITH TIME ZONE,
  total_votes INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_by UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE
);

-- Forum Poll Options Table
CREATE TABLE forum_poll_options (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  poll_id UUID NOT NULL REFERENCES forum_polls(id) ON DELETE CASCADE,
  text TEXT NOT NULL,
  vote_count INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Forum Poll Votes Table
CREATE TABLE forum_poll_votes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  poll_id UUID NOT NULL REFERENCES forum_polls(id) ON DELETE CASCADE,
  option_id UUID NOT NULL REFERENCES forum_poll_options(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Unique constraint to prevent duplicate votes
  CONSTRAINT forum_poll_votes_unique UNIQUE (poll_id, user_id)
);

-- Forum Subscriptions Table
CREATE TABLE forum_subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  target_type TEXT NOT NULL CHECK (target_type IN ('forum', 'thread', 'category')),
  target_id UUID NOT NULL,
  type TEXT NOT NULL DEFAULT 'immediate' CHECK (type IN ('none', 'immediate', 'daily', 'weekly', 'digest')),
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Unique constraint to prevent duplicate subscriptions
  CONSTRAINT forum_subscriptions_unique UNIQUE (user_id, target_type, target_id)
);

-- Forum Notifications Table
CREATE TABLE forum_notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  type TEXT NOT NULL CHECK (type IN ('mention', 'reply', 'like', 'thread_created', 'thread_updated', 'moderation_action', 'poll_created', 'poll_ended', 'badge_earned')),
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  data JSONB NOT NULL DEFAULT '{}',
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  expires_at TIMESTAMP WITH TIME ZONE
);

-- Forum User Badges Table
CREATE TABLE forum_user_badges (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  badge_id TEXT NOT NULL,
  name TEXT NOT NULL,
  description TEXT,
  icon TEXT,
  color TEXT,
  earned_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  category TEXT NOT NULL CHECK (category IN ('participation', 'contribution', 'moderation', 'expertise', 'community', 'achievement')),
  
  -- Unique constraint to prevent duplicate badges
  CONSTRAINT forum_user_badges_unique UNIQUE (user_id, badge_id)
);

-- Forum Moderation Queue Table
CREATE TABLE forum_moderation_queue (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  item_type TEXT NOT NULL CHECK (item_type IN ('thread', 'post', 'user', 'attachment')),
  item_id UUID NOT NULL,
  reason TEXT NOT NULL,
  reporter_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  auto_flagged BOOLEAN DEFAULT FALSE,
  ai_analysis JSONB,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'in_review', 'resolved', 'dismissed', 'escalated')),
  priority TEXT DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
  assigned_to UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  resolved_at TIMESTAMP WITH TIME ZONE,
  resolution_note TEXT
);

-- Forum User Preferences Table
CREATE TABLE forum_user_preferences (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  email_notifications BOOLEAN DEFAULT TRUE,
  push_notifications BOOLEAN DEFAULT TRUE,
  mention_notifications BOOLEAN DEFAULT TRUE,
  reply_notifications BOOLEAN DEFAULT TRUE,
  digest_frequency TEXT DEFAULT 'daily' CHECK (digest_frequency IN ('never', 'daily', 'weekly', 'monthly')),
  theme TEXT DEFAULT 'auto' CHECK (theme IN ('light', 'dark', 'auto')),
  language TEXT DEFAULT 'en',
  timezone TEXT DEFAULT 'UTC',
  signature TEXT,
  auto_subscribe BOOLEAN DEFAULT FALSE,
  show_avatars BOOLEAN DEFAULT TRUE,
  posts_per_page INTEGER DEFAULT 20,
  embed_media BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Unique constraint for one preference record per user
  CONSTRAINT forum_user_preferences_unique UNIQUE (user_id)
);

-- Forum Thread Attachments Junction Table
CREATE TABLE forum_thread_attachments (
  thread_id UUID NOT NULL REFERENCES forum_threads(id) ON DELETE CASCADE,
  attachment_id UUID NOT NULL REFERENCES forum_attachments(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  PRIMARY KEY (thread_id, attachment_id)
);

-- Forum Post Attachments Junction Table
CREATE TABLE forum_post_attachments (
  post_id UUID NOT NULL REFERENCES forum_posts(id) ON DELETE CASCADE,
  attachment_id UUID NOT NULL REFERENCES forum_attachments(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  PRIMARY KEY (post_id, attachment_id)
);

-- Forum User Stats Table (for gamification and analytics)
CREATE TABLE forum_user_stats (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  thread_count INTEGER DEFAULT 0,
  post_count INTEGER DEFAULT 0,
  like_count INTEGER DEFAULT 0,
  reputation INTEGER DEFAULT 0,
  last_active TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Unique constraint for one stats record per user
  CONSTRAINT forum_user_stats_unique UNIQUE (user_id)
);

-- Forum Analytics Table (for tracking engagement metrics)
CREATE TABLE forum_analytics (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  date DATE NOT NULL,
  total_threads INTEGER DEFAULT 0,
  total_posts INTEGER DEFAULT 0,
  active_users INTEGER DEFAULT 0,
  new_threads INTEGER DEFAULT 0,
  new_posts INTEGER DEFAULT 0,
  avg_posts_per_thread DECIMAL(10, 2) DEFAULT 0,
  avg_response_time INTEGER DEFAULT 0, -- in minutes
  thread_resolution_rate DECIMAL(5, 2) DEFAULT 0, -- percentage
  user_retention_rate DECIMAL(5, 2) DEFAULT 0, -- percentage
  daily_active_users INTEGER DEFAULT 0,
  weekly_active_users INTEGER DEFAULT 0,
  monthly_active_users INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Unique constraint for one analytics record per date
  CONSTRAINT forum_analytics_date_unique UNIQUE (date)
);

-- Indexes for performance optimization
CREATE INDEX idx_forum_categories_parent_id ON forum_categories(parent_id);
CREATE INDEX idx_forum_categories_sort_order ON forum_categories(sort_order);
CREATE INDEX idx_forums_category_id ON forums(category_id);
CREATE INDEX idx_forums_created_by ON forums(created_by);
CREATE INDEX idx_forums_type ON forums(type);
CREATE INDEX idx_forum_threads_forum_id ON forum_threads(forum_id);
CREATE INDEX idx_forum_threads_created_by ON forum_threads(created_by);
CREATE INDEX idx_forum_threads_created_at ON forum_threads(created_at DESC);
CREATE INDEX idx_forum_threads_last_post_at ON forum_threads(last_post_at DESC);
CREATE INDEX idx_forum_threads_status ON forum_threads(status);
CREATE INDEX idx_forum_threads_moderation_status ON forum_threads(moderation_status);
CREATE INDEX idx_forum_threads_tags ON forum_threads USING GIN(tags);
CREATE INDEX idx_forum_posts_thread_id ON forum_posts(thread_id);
CREATE INDEX idx_forum_posts_parent_id ON forum_posts(parent_id);
CREATE INDEX idx_forum_posts_created_by ON forum_posts(created_by);
CREATE INDEX idx_forum_posts_created_at ON forum_posts(created_at);
CREATE INDEX idx_forum_posts_moderation_status ON forum_posts(moderation_status);
CREATE INDEX idx_forum_attachments_type ON forum_attachments(type);
CREATE INDEX idx_forum_mentions_user_id ON forum_mentions(user_id);
CREATE INDEX idx_forum_mentions_is_read ON forum_mentions(is_read);
CREATE INDEX idx_forum_mentions_thread_id ON forum_mentions(thread_id);
CREATE INDEX idx_forum_mentions_post_id ON forum_mentions(post_id);
CREATE INDEX idx_forum_reactions_user_id ON forum_reactions(user_id);
CREATE INDEX idx_forum_reactions_thread_id ON forum_reactions(thread_id);
CREATE INDEX idx_forum_reactions_post_id ON forum_reactions(post_id);
CREATE INDEX idx_forum_quotes_post_id ON forum_quotes(post_id);
CREATE INDEX idx_forum_quotes_author_id ON forum_quotes(author_id);
CREATE INDEX idx_forum_polls_thread_id ON forum_polls(thread_id);
CREATE INDEX idx_forum_polls_ends_at ON forum_polls(ends_at);
CREATE INDEX idx_forum_poll_options_poll_id ON forum_poll_options(poll_id);
CREATE INDEX idx_forum_poll_votes_poll_id ON forum_poll_votes(poll_id);
CREATE INDEX idx_forum_poll_votes_user_id ON forum_poll_votes(user_id);
CREATE INDEX idx_forum_subscriptions_user_id ON forum_subscriptions(user_id);
CREATE INDEX idx_forum_subscriptions_target ON forum_subscriptions(target_type, target_id);
CREATE INDEX idx_forum_subscriptions_is_active ON forum_subscriptions(is_active);
CREATE INDEX idx_forum_notifications_user_id ON forum_notifications(user_id);
CREATE INDEX idx_forum_notifications_is_read ON forum_notifications(is_read);
CREATE INDEX idx_forum_notifications_created_at ON forum_notifications(created_at DESC);
CREATE INDEX idx_forum_user_badges_user_id ON forum_user_badges(user_id);
CREATE INDEX idx_forum_user_badges_category ON forum_user_badges(category);
CREATE INDEX idx_forum_moderation_queue_item ON forum_moderation_queue(item_type, item_id);
CREATE INDEX idx_forum_moderation_queue_status ON forum_moderation_queue(status);
CREATE INDEX idx_forum_moderation_queue_priority ON forum_moderation_queue(priority);
CREATE INDEX idx_forum_moderation_queue_assigned_to ON forum_moderation_queue(assigned_to);
CREATE INDEX idx_forum_moderation_queue_created_at ON forum_moderation_queue(created_at DESC);
CREATE INDEX idx_forum_user_stats_user_id ON forum_user_stats(user_id);
CREATE INDEX idx_forum_user_stats_reputation ON forum_user_stats(reputation DESC);
CREATE INDEX idx_forum_analytics_date ON forum_analytics(date DESC);

-- Row Level Security (RLS) Policies
ALTER TABLE forum_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE forums ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_threads ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_attachments ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_mentions ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_reactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_quotes ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_polls ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_poll_options ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_poll_votes ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_user_badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_moderation_queue ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_user_preferences ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_user_stats ENABLE ROW LEVEL SECURITY;
ALTER TABLE forum_analytics ENABLE ROW LEVEL SECURITY;

-- RLS Policies for forum_categories
CREATE POLICY "Users can view public categories" ON forum_categories
  FOR SELECT USING (is_private = FALSE OR created_by = auth.uid());

CREATE POLICY "Admins can manage all categories" ON forum_categories
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM auth.users 
      WHERE auth.users.id = auth.uid() 
      AND auth.users.raw_user_meta_data->>'role' = 'admin'
    )
  );

-- RLS Policies for forums
CREATE POLICY "Users can view public forums" ON forums
  FOR SELECT USING (
    is_private = FALSE OR 
    created_by = auth.uid() OR
    EXISTS (
      SELECT 1 FROM forum_categories 
      WHERE forum_categories.id = forums.category_id 
      AND (forum_categories.is_private = FALSE OR forum_categories.created_by = auth.uid())
    )
  );

CREATE POLICY "Admins can manage all forums" ON forums
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM auth.users 
      WHERE auth.users.id = auth.uid() 
      AND auth.users.raw_user_meta_data->>'role' = 'admin'
    )
  );

-- RLS Policies for forum_threads
CREATE POLICY "Users can view public threads" ON forum_threads
  FOR SELECT USING (
    is_deleted = FALSE AND
    EXISTS (
      SELECT 1 FROM forums 
      WHERE forums.id = forum_threads.forum_id 
      AND (forums.is_private = FALSE OR forums.created_by = auth.uid())
    )
  );

CREATE POLICY "Users can create threads in accessible forums" ON forum_threads
  FOR INSERT WITH CHECK (
    created_by = auth.uid() AND
    EXISTS (
      SELECT 1 FROM forums 
      WHERE forums.id = forum_threads.forum_id 
      AND (forums.is_private = FALSE OR forums.created_by = auth.uid())
    )
  );

CREATE POLICY "Users can update their own threads" ON forum_threads
  FOR UPDATE USING (created_by = auth.uid());

CREATE POLICY "Admins can manage all threads" ON forum_threads
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM auth.users 
      WHERE auth.users.id = auth.uid() 
      AND auth.users.raw_user_meta_data->>'role' = 'admin'
    )
  );

-- RLS Policies for forum_posts
CREATE POLICY "Users can view public posts" ON forum_posts
  FOR SELECT USING (
    is_deleted = FALSE AND
    EXISTS (
      SELECT 1 FROM forum_threads 
      WHERE forum_threads.id = forum_posts.thread_id 
      AND forum_threads.is_deleted = FALSE
      AND EXISTS (
        SELECT 1 FROM forums 
        WHERE forums.id = forum_threads.forum_id 
        AND (forums.is_private = FALSE OR forums.created_by = auth.uid())
      )
    )
  );

CREATE POLICY "Users can create posts in accessible threads" ON forum_posts
  FOR INSERT WITH CHECK (
    created_by = auth.uid() AND
    EXISTS (
      SELECT 1 FROM forum_threads 
      WHERE forum_threads.id = forum_posts.thread_id 
      AND forum_threads.is_deleted = FALSE
      AND forum_threads.is_locked = FALSE
      AND EXISTS (
        SELECT 1 FROM forums 
        WHERE forums.id = forum_threads.forum_id 
        AND (forums.is_private = FALSE OR forums.created_by = auth.uid())
      )
    )
  );

CREATE POLICY "Users can update their own posts" ON forum_posts
  FOR UPDATE USING (created_by = auth.uid());

CREATE POLICY "Admins can manage all posts" ON forum_posts
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM auth.users 
      WHERE auth.users.id = auth.uid() 
      AND auth.users.raw_user_meta_data->>'role' = 'admin'
    )
  );

-- RLS Policies for forum_mentions
CREATE POLICY "Users can view their own mentions" ON forum_mentions
  FOR SELECT USING (user_id = auth.uid());

CREATE POLICY "Users can update their own mentions" ON forum_mentions
  FOR UPDATE USING (user_id = auth.uid());

-- RLS Policies for forum_reactions
CREATE POLICY "Users can view all reactions" ON forum_reactions
  FOR SELECT USING (true);

CREATE POLICY "Users can create their own reactions" ON forum_reactions
  FOR INSERT WITH CHECK (user_id = auth.uid());

CREATE POLICY "Users can delete their own reactions" ON forum_reactions
  FOR DELETE USING (user_id = auth.uid());

-- RLS Policies for forum_subscriptions
CREATE POLICY "Users can manage their own subscriptions" ON forum_subscriptions
  FOR ALL USING (user_id = auth.uid());

-- RLS Policies for forum_notifications
CREATE POLICY "Users can view their own notifications" ON forum_notifications
  FOR SELECT USING (user_id = auth.uid());

CREATE POLICY "Users can update their own notifications" ON forum_notifications
  FOR UPDATE USING (user_id = auth.uid());

-- RLS Policies for forum_user_badges
CREATE POLICY "Users can view all badges" ON forum_user_badges
  FOR SELECT USING (true);

-- RLS Policies for forum_user_preferences
CREATE POLICY "Users can manage their own preferences" ON forum_user_preferences
  FOR ALL USING (user_id = auth.uid());

-- RLS Policies for forum_user_stats
CREATE POLICY "Users can view all stats" ON forum_user_stats
  FOR SELECT USING (true);

-- RLS Policies for forum_analytics
CREATE POLICY "Admins can view analytics" ON forum_analytics
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM auth.users 
      WHERE auth.users.id = auth.uid() 
      AND auth.users.raw_user_meta_data->>'role' = 'admin'
    )
  );

-- Triggers for automatic timestamp updates
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_forum_categories_updated_at BEFORE UPDATE ON forum_categories
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_forums_updated_at BEFORE UPDATE ON forums
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_forum_threads_updated_at BEFORE UPDATE ON forum_threads
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_forum_posts_updated_at BEFORE UPDATE ON forum_posts
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_forum_subscriptions_updated_at BEFORE UPDATE ON forum_subscriptions
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_forum_user_preferences_updated_at BEFORE UPDATE ON forum_user_preferences
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_forum_user_stats_updated_at BEFORE UPDATE ON forum_user_stats
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Triggers for maintaining counts and statistics
CREATE OR REPLACE FUNCTION update_forum_thread_counts()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    UPDATE forums SET 
      thread_count = thread_count + 1,
      last_post_at = NEW.created_at,
      last_post_by = NEW.created_by
    WHERE id = NEW.forum_id;
    RETURN NEW;
  ELSIF TG_OP = 'UPDATE' THEN
    IF OLD.is_deleted != NEW.is_deleted THEN
      IF NEW.is_deleted = TRUE THEN
        UPDATE forums SET 
          thread_count = thread_count - 1
        WHERE id = NEW.forum_id;
      ELSE
        UPDATE forums SET 
          thread_count = thread_count + 1
        WHERE id = NEW.forum_id;
      END IF;
    END IF;
    RETURN NEW;
  ELSIF TG_OP = 'DELETE' THEN
    UPDATE forums SET 
      thread_count = thread_count - 1
    WHERE id = OLD.forum_id;
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER forum_thread_counts_trigger
  AFTER INSERT OR UPDATE OR DELETE ON forum_threads
  FOR EACH ROW EXECUTE FUNCTION update_forum_thread_counts();

CREATE OR REPLACE FUNCTION update_forum_post_counts()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    UPDATE forum_threads SET 
      reply_count = reply_count + 1,
      last_post_at = NEW.created_at,
      last_post_by = NEW.created_by
    WHERE id = NEW.thread_id;
    
    UPDATE forums SET 
      post_count = post_count + 1,
      last_post_at = NEW.created_at,
      last_post_by = NEW.created_by
    WHERE id = (SELECT forum_id FROM forum_threads WHERE id = NEW.thread_id);
    
    RETURN NEW;
  ELSIF TG_OP = 'UPDATE' THEN
    IF OLD.is_deleted != NEW.is_deleted THEN
      IF NEW.is_deleted = TRUE THEN
        UPDATE forum_threads SET 
          reply_count = reply_count - 1
        WHERE id = NEW.thread_id;
        
        UPDATE forums SET 
          post_count = post_count - 1
        WHERE id = (SELECT forum_id FROM forum_threads WHERE id = NEW.thread_id);
      ELSE
        UPDATE forum_threads SET 
          reply_count = reply_count + 1
        WHERE id = NEW.thread_id;
        
        UPDATE forums SET 
          post_count = post_count + 1
        WHERE id = (SELECT forum_id FROM forum_threads WHERE id = NEW.thread_id);
      END IF;
    END IF;
    RETURN NEW;
  ELSIF TG_OP = 'DELETE' THEN
    UPDATE forum_threads SET 
      reply_count = reply_count - 1
    WHERE id = OLD.thread_id;
    
    UPDATE forums SET 
      post_count = post_count - 1
    WHERE id = (SELECT forum_id FROM forum_threads WHERE id = OLD.thread_id);
    
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER forum_post_counts_trigger
  AFTER INSERT OR UPDATE OR DELETE ON forum_posts
  FOR EACH ROW EXECUTE FUNCTION update_forum_post_counts();

-- Function to initialize user stats when a new user registers
CREATE OR REPLACE FUNCTION initialize_forum_user_stats()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO forum_user_stats (user_id) VALUES (NEW.id);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER initialize_forum_user_stats_trigger
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION initialize_forum_user_stats();

-- Function to update user stats based on activity
CREATE OR REPLACE FUNCTION update_user_forum_stats()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF TG_TABLE_NAME = 'forum_threads' THEN
      UPDATE forum_user_stats SET 
        thread_count = thread_count + 1,
        last_active = NOW(),
        updated_at = NOW()
      WHERE user_id = NEW.created_by;
    ELSIF TG_TABLE_NAME = 'forum_posts' THEN
      UPDATE forum_user_stats SET 
        post_count = post_count + 1,
        last_active = NOW(),
        updated_at = NOW()
      WHERE user_id = NEW.created_by;
    END IF;
    RETURN NEW;
  ELSIF TG_OP = 'UPDATE' THEN
    IF TG_TABLE_NAME = 'forum_threads' AND OLD.is_deleted != NEW.is_deleted THEN
      IF NEW.is_deleted = TRUE THEN
        UPDATE forum_user_stats SET 
          thread_count = thread_count - 1,
          updated_at = NOW()
        WHERE user_id = NEW.created_by;
      ELSE
        UPDATE forum_user_stats SET 
          thread_count = thread_count + 1,
          updated_at = NOW()
        WHERE user_id = NEW.created_by;
      END IF;
    ELSIF TG_TABLE_NAME = 'forum_posts' AND OLD.is_deleted != NEW.is_deleted THEN
      IF NEW.is_deleted = TRUE THEN
        UPDATE forum_user_stats SET 
          post_count = post_count - 1,
          updated_at = NOW()
        WHERE user_id = NEW.created_by;
      ELSE
        UPDATE forum_user_stats SET 
          post_count = post_count + 1,
          updated_at = NOW()
        WHERE user_id = NEW.created_by;
      END IF;
    END IF;
    RETURN NEW;
  ELSIF TG_OP = 'DELETE' THEN
    IF TG_TABLE_NAME = 'forum_threads' THEN
      UPDATE forum_user_stats SET 
        thread_count = thread_count - 1,
        updated_at = NOW()
      WHERE user_id = OLD.created_by;
    ELSIF TG_TABLE_NAME = 'forum_posts' THEN
      UPDATE forum_user_stats SET 
        post_count = post_count - 1,
        updated_at = NOW()
      WHERE user_id = OLD.created_by;
    END IF;
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_user_forum_stats_threads_trigger
  AFTER INSERT OR UPDATE OR DELETE ON forum_threads
  FOR EACH ROW EXECUTE FUNCTION update_user_forum_stats();

CREATE TRIGGER update_user_forum_stats_posts_trigger
  AFTER INSERT OR UPDATE OR DELETE ON forum_posts
  FOR EACH ROW EXECUTE FUNCTION update_user_forum_stats();

-- Function to update poll vote counts
CREATE OR REPLACE FUNCTION update_poll_vote_counts()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    UPDATE forum_poll_options SET 
      vote_count = vote_count + 1
    WHERE id = NEW.option_id;
    
    UPDATE forum_polls SET 
      total_votes = total_votes + 1
    WHERE id = NEW.poll_id;
    
    RETURN NEW;
  ELSIF TG_OP = 'UPDATE' THEN
    -- Handle vote changes if needed
    UPDATE forum_poll_options SET 
      vote_count = (SELECT COUNT(*) FROM forum_poll_votes WHERE option_id = forum_poll_options.id)
    WHERE id = NEW.option_id;
    
    UPDATE forum_polls SET 
      total_votes = (SELECT COUNT(*) FROM forum_poll_votes WHERE poll_id = forum_polls.id)
    WHERE id = NEW.poll_id;
    
    RETURN NEW;
  ELSIF TG_OP = 'DELETE' THEN
    UPDATE forum_poll_options SET 
      vote_count = vote_count - 1
    WHERE id = OLD.option_id;
    
    UPDATE forum_polls SET 
      total_votes = total_votes - 1
    WHERE id = OLD.poll_id;
    
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_poll_vote_counts_trigger
  AFTER INSERT OR UPDATE OR DELETE ON forum_poll_votes
  FOR EACH ROW EXECUTE FUNCTION update_poll_vote_counts();