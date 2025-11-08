-- EduConnect Calendar Database Schema
-- This schema supports multi-calendar synchronization, intelligent scheduling, and comprehensive event management

-- Enable pgvector extension for semantic search and AI-powered features
CREATE EXTENSION IF NOT EXISTS vector;

-- Calendar Categories for organizing events
CREATE TABLE IF NOT EXISTS calendar_categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID NOT NULL REFERENCES schools(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    color VARCHAR(20) DEFAULT '#3174ad',
    icon VARCHAR(100),
    is_default BOOLEAN DEFAULT false,
    is_active BOOLEAN DEFAULT true,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT unique_category_name_per_school UNIQUE(school_id, name)
);

-- Calendars Table for managing multiple calendars
CREATE TABLE IF NOT EXISTS calendars (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    school_id UUID NOT NULL REFERENCES schools(id) ON DELETE CASCADE,
    owner_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    color VARCHAR(20) DEFAULT '#3174ad',
    background_color VARCHAR(20) DEFAULT '#ffffff',
    foreground_color VARCHAR(20) DEFAULT '#000000',
    timezone VARCHAR(50) DEFAULT 'UTC',
    is_primary BOOLEAN DEFAULT false,
    is_default BOOLEAN DEFAULT false,
    is_public BOOLEAN DEFAULT false,
    is_shared BOOLEAN DEFAULT false,
    access_role VARCHAR(20) DEFAULT 'owner' CHECK (access_role IN ('owner', 'reader', 'writer', 'free_busy')),
    visibility VARCHAR(20) DEFAULT 'private' CHECK (visibility IN ('public', 'private', 'shared')),
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT unique_calendar_name_per_owner UNIQUE(owner_id, name)
);

-- Calendar Events Table
CREATE TABLE IF NOT EXISTS calendar_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    calendar_id UUID NOT NULL REFERENCES calendars(id) ON DELETE CASCADE,
    title VARCHAR(500) NOT NULL,
    description TEXT,
    start_time TIMESTAMP WITH TIME ZONE NOT NULL,
    end_time TIMESTAMP WITH TIME ZONE NOT NULL,
    all_day BOOLEAN DEFAULT false,
    timezone VARCHAR(50) DEFAULT 'UTC',
    location TEXT,
    visibility VARCHAR(20) DEFAULT 'default' CHECK (visibility IN ('default', 'public', 'private', 'confidential')),
    transparency VARCHAR(20) DEFAULT 'opaque' CHECK (transparency IN ('opaque', 'transparent')),
    status VARCHAR(20) DEFAULT 'confirmed' CHECK (status IN ('confirmed', 'tentative', 'cancelled', 'draft')),
    priority VARCHAR(20) DEFAULT 'normal' CHECK (priority IN ('low', 'normal', 'high', 'urgent')),
    color_id VARCHAR(20),
    category_id UUID REFERENCES calendar_categories(id) ON DELETE SET NULL,
    created_by UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    updated_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Full-text search vector
    search_vector tsvector,
    
    -- Vector embeddings for AI-powered features
    embedding vector(1536),
    
    -- Metadata for flexible event properties
    metadata JSONB DEFAULT '{}',
    
    CONSTRAINT valid_event_times CHECK (end_time > start_time)
);

-- Event Recurrence Rules
CREATE TABLE IF NOT EXISTS event_recurrence_rules (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID NOT NULL REFERENCES calendar_events(id) ON DELETE CASCADE,
    recurrence_type VARCHAR(20) NOT NULL CHECK (recurrence_type IN ('daily', 'weekly', 'monthly', 'yearly')),
    interval INTEGER DEFAULT 1 CHECK (interval > 0),
    count INTEGER CHECK (count > 0),
    until_date TIMESTAMP WITH TIME ZONE,
    days INTEGER[], -- 1-7 (Monday-Sunday)
    day_of_month INTEGER CHECK (day_of_month >= 1 AND day_of_month <= 31),
    day_of_week INTEGER CHECK (day_of_week >= 1 AND day_of_week <= 7),
    week_of_month INTEGER CHECK (week_of_month >= 1 AND week_of_month <= 5),
    month_of_year INTEGER CHECK (month_of_year >= 1 AND month_of_year <= 12),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Event Recurrence Exceptions
CREATE TABLE IF NOT EXISTS event_recurrence_exceptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    recurrence_rule_id UUID NOT NULL REFERENCES event_recurrence_rules(id) ON DELETE CASCADE,
    exception_date TIMESTAMP WITH TIME ZONE NOT NULL,
    is_cancelled BOOLEAN DEFAULT false,
    original_event_id UUID REFERENCES calendar_events(id) ON DELETE SET NULL,
    modified_event_data JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Event Attendees
CREATE TABLE IF NOT EXISTS event_attendees (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID NOT NULL REFERENCES calendar_events(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    email VARCHAR(255) NOT NULL,
    name VARCHAR(255),
    response_status VARCHAR(20) DEFAULT 'needsAction' CHECK (response_status IN ('needsAction', 'accepted', 'declined', 'tentative')),
    is_organizer BOOLEAN DEFAULT false,
    is_resource BOOLEAN DEFAULT false,
    is_optional BOOLEAN DEFAULT false,
    comment TEXT,
    invited_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    responded_at TIMESTAMP WITH TIME ZONE,
    
    CONSTRAINT unique_event_attendee UNIQUE(event_id, email)
);

-- Event Reminders
CREATE TABLE IF NOT EXISTS event_reminders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID NOT NULL REFERENCES calendar_events(id) ON DELETE CASCADE,
    method VARCHAR(20) NOT NULL CHECK (method IN ('email', 'popup', 'sms', 'push')),
    minutes_before INTEGER NOT NULL CHECK (minutes_before >= 0),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Event Attachments
CREATE TABLE IF NOT EXISTS event_attachments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID NOT NULL REFERENCES calendar_events(id) ON DELETE CASCADE,
    title VARCHAR(500) NOT NULL,
    url VARCHAR(1000) NOT NULL,
    mime_type VARCHAR(255),
    size BIGINT,
    icon_link VARCHAR(1000),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Calendar Integrations
CREATE TABLE IF NOT EXISTS calendar_integrations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    platform VARCHAR(20) NOT NULL CHECK (platform IN ('educonnect', 'google', 'outlook', 'apple', 'caldav')),
    external_id VARCHAR(500) NOT NULL,
    calendar_id UUID REFERENCES calendars(id) ON DELETE SET NULL,
    is_connected BOOLEAN DEFAULT false,
    is_active BOOLEAN DEFAULT true,
    sync_status VARCHAR(20) DEFAULT 'pending' CHECK (sync_status IN ('synced', 'pending', 'error', 'disabled')),
    sync_direction VARCHAR(20) DEFAULT 'bidirectional' CHECK (sync_direction IN ('inbound', 'outbound', 'bidirectional')),
    access_token TEXT,
    refresh_token TEXT,
    expires_at TIMESTAMP WITH TIME ZONE,
    scopes TEXT[],
    sync_settings JSONB DEFAULT '{}',
    last_sync_at TIMESTAMP WITH TIME ZONE,
    sync_error TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT unique_user_platform_integration UNIQUE(user_id, platform)
);

-- Event Mappings for cross-platform synchronization
CREATE TABLE IF NOT EXISTS event_mappings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    local_event_id UUID NOT NULL REFERENCES calendar_events(id) ON DELETE CASCADE,
    platform VARCHAR(20) NOT NULL CHECK (platform IN ('educonnect', 'google', 'outlook', 'apple', 'caldav')),
    external_event_id VARCHAR(500) NOT NULL,
    external_calendar_id VARCHAR(500),
    sync_direction VARCHAR(20) NOT NULL CHECK (sync_direction IN ('inbound', 'outbound', 'bidirectional')),
    last_sync_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    sync_status VARCHAR(20) DEFAULT 'synced' CHECK (sync_status IN ('synced', 'pending', 'error', 'conflict')),
    sync_data JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT unique_event_mapping UNIQUE(local_event_id, platform, external_event_id)
);

-- Calendar Permissions
CREATE TABLE IF NOT EXISTS calendar_permissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    calendar_id UUID NOT NULL REFERENCES calendars(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    role_id UUID REFERENCES roles(id) ON DELETE CASCADE,
    class_id UUID REFERENCES classes(id) ON DELETE CASCADE,
    permission VARCHAR(20) NOT NULL CHECK (permission IN ('view', 'create', 'edit', 'delete', 'share', 'admin')),
    granted_by UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    granted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    expires_at TIMESTAMP WITH TIME ZONE,
    
    CONSTRAINT unique_calendar_permission UNIQUE(calendar_id, user_id, permission),
    CONSTRAINT permission_target_check CHECK (
        (user_id IS NOT NULL) OR 
        (role_id IS NOT NULL) OR 
        (class_id IS NOT NULL)
    )
);

-- Scheduling Requests
CREATE TABLE IF NOT EXISTS scheduling_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(500) NOT NULL,
    description TEXT,
    duration INTEGER NOT NULL CHECK (duration > 0), -- in minutes
    requested_by UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    attendees UUID[] NOT NULL DEFAULT '{}',
    required_attendees UUID[] DEFAULT '{}',
    optional_attendees UUID[] DEFAULT '{}',
    resources UUID[] DEFAULT '{}',
    location TEXT,
    is_online_meeting BOOLEAN DEFAULT false,
    timezone VARCHAR(50) DEFAULT 'UTC',
    preferred_times JSONB DEFAULT '[]', -- Array of time slot objects
    constraints JSONB DEFAULT '{}', -- Array of constraint objects
    priority VARCHAR(20) DEFAULT 'normal' CHECK (priority IN ('low', 'normal', 'high', 'urgent')),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'completed', 'failed', 'cancelled')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Scheduling Suggestions
CREATE TABLE IF NOT EXISTS scheduling_suggestions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    request_id UUID NOT NULL REFERENCES scheduling_requests(id) ON DELETE CASCADE,
    start_time TIMESTAMP WITH TIME ZONE NOT NULL,
    end_time TIMESTAMP WITH TIME ZONE NOT NULL,
    score DECIMAL(5,2) NOT NULL CHECK (score >= 0 AND score <= 100),
    reasoning TEXT,
    conflicts JSONB DEFAULT '[]', -- Array of conflict objects
    algorithm VARCHAR(50) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT valid_suggestion_times CHECK (end_time > start_time)
);

-- Calendar Conflicts
CREATE TABLE IF NOT EXISTS calendar_conflicts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID NOT NULL REFERENCES calendar_events(id) ON DELETE CASCADE,
    conflict_event_id UUID REFERENCES calendar_events(id) ON DELETE CASCADE,
    conflict_type VARCHAR(20) NOT NULL CHECK (conflict_type IN ('time_conflict', 'resource_conflict', 'attendee_conflict', 'double_booking')),
    severity VARCHAR(20) NOT NULL CHECK (severity IN ('low', 'medium', 'high', 'critical')),
    resolution_strategy VARCHAR(20) CHECK (resolution_strategy IN ('reschedule', 'cancel', 'override', 'manual')),
    resolution_data JSONB,
    is_resolved BOOLEAN DEFAULT false,
    detected_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    resolved_at TIMESTAMP WITH TIME ZONE,
    resolved_by UUID REFERENCES users(id) ON DELETE SET NULL
);

-- Calendar Analytics
CREATE TABLE IF NOT EXISTS calendar_analytics (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    period VARCHAR(20) NOT NULL CHECK (period IN ('daily', 'weekly', 'monthly', 'quarterly', 'yearly')),
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    total_events INTEGER DEFAULT 0,
    events_by_category JSONB DEFAULT '{}',
    events_by_type JSONB DEFAULT '{}',
    time_spent_in_meetings INTEGER DEFAULT 0, -- in minutes
    average_meeting_duration INTEGER DEFAULT 0, -- in minutes
    busiest_day VARCHAR(20),
    busiest_hour INTEGER CHECK (busiest_hour >= 0 AND busiest_hour <= 23),
    conflict_rate DECIMAL(5,2) DEFAULT 0, -- percentage
    attendance_rate DECIMAL(5,2) DEFAULT 0, -- percentage
    response_rate DECIMAL(5,2) DEFAULT 0, -- percentage
    cancellation_rate DECIMAL(5,2) DEFAULT 0, -- percentage
    rescheduling_rate DECIMAL(5,2) DEFAULT 0, -- percentage
    productivity_score DECIMAL(5,2) DEFAULT 0, -- 0-100 scale
    work_life_balance_score DECIMAL(5,2) DEFAULT 0, -- 0-100 scale
    generated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT unique_user_period_analytics UNIQUE(user_id, period, period_start)
);

-- Calendar Usage Metrics
CREATE TABLE IF NOT EXISTS calendar_usage_metrics (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    events_created INTEGER DEFAULT 0,
    events_updated INTEGER DEFAULT 0,
    events_deleted INTEGER DEFAULT 0,
    events_viewed INTEGER DEFAULT 0,
    time_spent_in_calendar INTEGER DEFAULT 0, -- in minutes
    devices_used TEXT[] DEFAULT '{}',
    features_used TEXT[] DEFAULT '{}',
    integrations_used TEXT[] DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT unique_user_date_metrics UNIQUE(user_id, date)
);

-- Calendar Notifications
CREATE TABLE IF NOT EXISTS calendar_notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(50) NOT NULL CHECK (type IN ('event_reminder', 'event_invitation', 'event_update', 'event_cancellation', 'calendar_conflict', 'sync_error', 'scheduling_suggestion')),
    title VARCHAR(500) NOT NULL,
    body TEXT NOT NULL,
    data JSONB DEFAULT '{}',
    priority VARCHAR(20) DEFAULT 'normal' CHECK (priority IN ('low', 'normal', 'high', 'urgent')),
    is_read BOOLEAN DEFAULT false,
    is_sent BOOLEAN DEFAULT false,
    scheduled_for TIMESTAMP WITH TIME ZONE,
    sent_at TIMESTAMP WITH TIME ZONE,
    read_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    expires_at TIMESTAMP WITH TIME ZONE
);

-- Calendar Settings
CREATE TABLE IF NOT EXISTS calendar_settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    default_view VARCHAR(20) DEFAULT 'month' CHECK (default_view IN ('month', 'week', 'day', 'agenda', 'timeline', 'year')),
    default_timezone VARCHAR(50) DEFAULT 'UTC',
    working_hours JSONB DEFAULT '{"start": "09:00", "end": "17:00", "days": [1,2,3,4,5]}',
    reminder_defaults JSONB DEFAULT '[{"method": "popup", "minutesBefore": 15}]',
    sync_settings JSONB DEFAULT '{"autoSync": true, "syncInterval": 300, "conflictResolution": "manual"}',
    display_settings JSONB DEFAULT '{"showWeekends": true, "showDeclined": false, "compactView": false}',
    notification_settings JSONB DEFAULT '{"email": true, "push": true, "desktop": true}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    CONSTRAINT unique_user_calendar_settings UNIQUE(user_id)
);

-- Calendar Subscriptions
CREATE TABLE IF NOT EXISTS calendar_subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    calendar_id UUID NOT NULL REFERENCES calendars(id) ON DELETE CASCADE,
    subscription_type VARCHAR(20) DEFAULT 'view' CHECK (subscription_type IN ('view', 'edit', 'admin')),
    is_active BOOLEAN DEFAULT true,
    notification_preferences JSONB DEFAULT '{}',
    subscribed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    unsubscribed_at TIMESTAMP WITH TIME ZONE,
    
    CONSTRAINT unique_user_calendar_subscription UNIQUE(user_id, calendar_id)
);

-- Indexes for Performance Optimization

-- Calendar events indexes
CREATE INDEX idx_calendar_events_calendar_id ON calendar_events(calendar_id);
CREATE INDEX idx_calendar_events_created_by ON calendar_events(created_by);
CREATE INDEX idx_calendar_events_category_id ON calendar_events(category_id);
CREATE INDEX idx_calendar_events_start_time ON calendar_events(start_time);
CREATE INDEX idx_calendar_events_end_time ON calendar_events(end_time);
CREATE INDEX idx_calendar_events_status ON calendar_events(status);
CREATE INDEX idx_calendar_events_visibility ON calendar_events(visibility);
CREATE INDEX idx_calendar_events_priority ON calendar_events(priority);
CREATE INDEX idx_calendar_events_all_day ON calendar_events(all_day);
CREATE INDEX idx_calendar_events_created_at ON calendar_events(created_at DESC);
CREATE INDEX idx_calendar_events_updated_at ON calendar_events(updated_at DESC);

-- Composite indexes for common queries
CREATE INDEX idx_calendar_events_time_range ON calendar_events(start_time, end_time);
CREATE INDEX idx_calendar_events_calendar_status ON calendar_events(calendar_id, status);
CREATE INDEX idx_calendar_events_user_time_range ON calendar_events(created_by, start_time, end_time);

-- Full-text search index
CREATE INDEX idx_calendar_events_search_vector ON calendar_events USING gin(search_vector);

-- Vector similarity search index
CREATE INDEX idx_calendar_events_embedding ON calendar_events USING ivfflat (embedding vector_cosine_ops) WITH (lists = 100);

-- Recurrence rules indexes
CREATE INDEX idx_event_recurrence_rules_event_id ON event_recurrence_rules(event_id);
CREATE INDEX idx_event_recurrence_rules_type ON event_recurrence_rules(recurrence_type);

-- Attendees indexes
CREATE INDEX idx_event_attendees_event_id ON event_attendees(event_id);
CREATE INDEX idx_event_attendees_user_id ON event_attendees(user_id);
CREATE INDEX idx_event_attendees_email ON event_attendees(email);
CREATE INDEX idx_event_attendees_response_status ON event_attendees(response_status);

-- Reminders indexes
CREATE INDEX idx_event_reminders_event_id ON event_reminders(event_id);
CREATE INDEX idx_event_reminders_method ON event_reminders(method);
CREATE INDEX idx_event_reminders_minutes_before ON event_reminders(minutes_before);

-- Integrations indexes
CREATE INDEX idx_calendar_integrations_user_id ON calendar_integrations(user_id);
CREATE INDEX idx_calendar_integrations_platform ON calendar_integrations(platform);
CREATE INDEX idx_calendar_integrations_sync_status ON calendar_integrations(sync_status);
CREATE INDEX idx_calendar_integrations_last_sync_at ON calendar_integrations(last_sync_at DESC);

-- Event mappings indexes
CREATE INDEX idx_event_mappings_local_event_id ON event_mappings(local_event_id);
CREATE INDEX idx_event_mappings_platform ON event_mappings(platform);
CREATE INDEX idx_event_mappings_sync_status ON event_mappings(sync_status);

-- Permissions indexes
CREATE INDEX idx_calendar_permissions_calendar_id ON calendar_permissions(calendar_id);
CREATE INDEX idx_calendar_permissions_user_id ON calendar_permissions(user_id);
CREATE INDEX idx_calendar_permissions_permission ON calendar_permissions(permission);

-- Scheduling indexes
CREATE INDEX idx_scheduling_requests_requested_by ON scheduling_requests(requested_by);
CREATE INDEX idx_scheduling_requests_status ON scheduling_requests(status);
CREATE INDEX idx_scheduling_requests_created_at ON scheduling_requests(created_at DESC);
CREATE INDEX idx_scheduling_suggestions_request_id ON scheduling_suggestions(request_id);
CREATE INDEX idx_scheduling_suggestions_score ON scheduling_suggestions(score DESC);

-- Conflicts indexes
CREATE INDEX idx_calendar_conflicts_event_id ON calendar_conflicts(event_id);
CREATE INDEX idx_calendar_conflicts_severity ON calendar_conflicts(severity);
CREATE INDEX idx_calendar_conflicts_is_resolved ON calendar_conflicts(is_resolved);

-- Analytics indexes
CREATE INDEX idx_calendar_analytics_user_id ON calendar_analytics(user_id);
CREATE INDEX idx_calendar_analytics_period ON calendar_analytics(period);
CREATE INDEX idx_calendar_analytics_period_start ON calendar_analytics(period_start DESC);

-- Usage metrics indexes
CREATE INDEX idx_calendar_usage_metrics_user_id ON calendar_usage_metrics(user_id);
CREATE INDEX idx_calendar_usage_metrics_date ON calendar_usage_metrics(date DESC);

-- Notifications indexes
CREATE INDEX idx_calendar_notifications_user_id ON calendar_notifications(user_id);
CREATE INDEX idx_calendar_notifications_type ON calendar_notifications(type);
CREATE INDEX idx_calendar_notifications_priority ON calendar_notifications(priority);
CREATE INDEX idx_calendar_notifications_is_read ON calendar_notifications(is_read);
CREATE INDEX idx_calendar_notifications_created_at ON calendar_notifications(created_at DESC);
CREATE INDEX idx_calendar_notifications_scheduled_for ON calendar_notifications(scheduled_for);

-- Settings indexes
CREATE INDEX idx_calendar_settings_user_id ON calendar_settings(user_id);

-- Subscriptions indexes
CREATE INDEX idx_calendar_subscriptions_user_id ON calendar_subscriptions(user_id);
CREATE INDEX idx_calendar_subscriptions_calendar_id ON calendar_subscriptions(calendar_id);
CREATE INDEX idx_calendar_subscriptions_is_active ON calendar_subscriptions(is_active);

-- Triggers for Automatic Updates

-- Update search vector when event content changes
CREATE OR REPLACE FUNCTION update_calendar_event_search_vector()
RETURNS TRIGGER AS $$
BEGIN
    NEW.search_vector := 
        setweight(to_tsvector('english', COALESCE(NEW.title, '')), 'A') ||
        setweight(to_tsvector('english', COALESCE(NEW.description, '')), 'B') ||
        setweight(to_tsvector('english', COALESCE(NEW.location, '')), 'C');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_calendar_event_search_vector
    BEFORE INSERT OR UPDATE ON calendar_events
    FOR EACH ROW EXECUTE FUNCTION update_calendar_event_search_vector();

-- Update updated_at timestamp
CREATE OR REPLACE FUNCTION update_calendar_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_calendar_events_updated_at
    BEFORE UPDATE ON calendar_events
    FOR EACH ROW EXECUTE FUNCTION update_calendar_updated_at_column();

CREATE TRIGGER trigger_calendars_updated_at
    BEFORE UPDATE ON calendars
    FOR EACH ROW EXECUTE FUNCTION update_calendar_updated_at_column();

CREATE TRIGGER trigger_calendar_integrations_updated_at
    BEFORE UPDATE ON calendar_integrations
    FOR EACH ROW EXECUTE FUNCTION update_calendar_updated_at_column();

CREATE TRIGGER trigger_calendar_settings_updated_at
    BEFORE UPDATE ON calendar_settings
    FOR EACH ROW EXECUTE FUNCTION update_calendar_updated_at_column();

-- Row Level Security Policies

-- Enable RLS on all tables
ALTER TABLE calendars ENABLE ROW LEVEL SECURITY;
ALTER TABLE calendar_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE calendar_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE calendar_integrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE event_mappings ENABLE ROW LEVEL SECURITY;
ALTER TABLE calendar_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE scheduling_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE scheduling_suggestions ENABLE ROW LEVEL SECURITY;
ALTER TABLE calendar_conflicts ENABLE ROW LEVEL SECURITY;
ALTER TABLE calendar_analytics ENABLE ROW LEVEL SECURITY;
ALTER TABLE calendar_usage_metrics ENABLE ROW LEVEL SECURITY;
ALTER TABLE calendar_notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE calendar_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE calendar_subscriptions ENABLE ROW LEVEL SECURITY;

-- Calendar access policies
CREATE POLICY "Users can view their own calendars" ON calendars
    FOR SELECT USING (
        owner_id = auth.uid() OR
        is_public = true OR
        id IN (
            SELECT calendar_id FROM calendar_permissions 
            WHERE user_id = auth.uid() AND permission IN ('view', 'create', 'edit', 'delete', 'admin')
        )
    );

CREATE POLICY "Users can create their own calendars" ON calendars
    FOR INSERT WITH CHECK (owner_id = auth.uid());

CREATE POLICY "Users can update their own calendars" ON calendars
    FOR UPDATE USING (
        owner_id = auth.uid() OR
        id IN (
            SELECT calendar_id FROM calendar_permissions 
            WHERE user_id = auth.uid() AND permission IN ('edit', 'admin')
        )
    );

CREATE POLICY "Users can delete their own calendars" ON calendars
    FOR DELETE USING (
        owner_id = auth.uid() OR
        id IN (
            SELECT calendar_id FROM calendar_permissions 
            WHERE user_id = auth.uid() AND permission IN ('delete', 'admin')
        )
    );

-- Calendar events access policies
CREATE POLICY "Users can view events from accessible calendars" ON calendar_events
    FOR SELECT USING (
        calendar_id IN (
            SELECT id FROM calendars 
            WHERE owner_id = auth.uid() OR
                  is_public = true OR
                  id IN (
                      SELECT calendar_id FROM calendar_permissions 
                      WHERE user_id = auth.uid() AND permission IN ('view', 'create', 'edit', 'delete', 'admin')
                  )
        )
    );

CREATE POLICY "Users can create events in accessible calendars" ON calendar_events
    FOR INSERT WITH CHECK (
        calendar_id IN (
            SELECT id FROM calendars 
            WHERE owner_id = auth.uid() OR
                  id IN (
                      SELECT calendar_id FROM calendar_permissions 
                      WHERE user_id = auth.uid() AND permission IN ('create', 'edit', 'admin')
                  )
        ) AND
        created_by = auth.uid()
    );

CREATE POLICY "Users can update their own events" ON calendar_events
    FOR UPDATE USING (
        created_by = auth.uid() OR
        calendar_id IN (
            SELECT id FROM calendars 
            WHERE owner_id = auth.uid() OR
                  id IN (
                      SELECT calendar_id FROM calendar_permissions 
                      WHERE user_id = auth.uid() AND permission IN ('edit', 'admin')
                  )
        )
    );

CREATE POLICY "Users can delete their own events" ON calendar_events
    FOR DELETE USING (
        created_by = auth.uid() OR
        calendar_id IN (
            SELECT id FROM calendars 
            WHERE owner_id = auth.uid() OR
                  id IN (
                      SELECT calendar_id FROM calendar_permissions 
                      WHERE user_id = auth.uid() AND permission IN ('delete', 'admin')
                  )
        )
    );

-- Similar policies for other tables...
CREATE POLICY "Users can manage their own integrations" ON calendar_integrations
    FOR ALL USING (user_id = auth.uid());

CREATE POLICY "Users can manage their own settings" ON calendar_settings
    FOR ALL USING (user_id = auth.uid());

CREATE POLICY "Users can manage their own notifications" ON calendar_notifications
    FOR ALL USING (user_id = auth.uid());

-- Functions for Advanced Calendar Features

-- Function for semantic search of events
CREATE OR REPLACE FUNCTION semantic_search_events(
    search_vector vector,
    search_query text DEFAULT '',
    filter_calendars uuid[] DEFAULT '{}',
    filter_categories uuid[] DEFAULT '{}',
    filter_start_time timestamp DEFAULT NULL,
    filter_end_time timestamp DEFAULT NULL,
    limit_count integer DEFAULT 20,
    offset_count integer DEFAULT 0
)
RETURNS TABLE(
    events jsonb,
    total bigint,
    search_time float
) AS $$
DECLARE
    start_time timestamp := clock_timestamp();
BEGIN
    RETURN QUERY
    SELECT 
        jsonb_agg(
            jsonb_build_object(
                'id', e.id,
                'title', e.title,
                'description', e.description,
                'start_time', e.start_time,
                'end_time', e.end_time,
                'all_day', e.all_day,
                'location', e.location,
                'visibility', e.visibility,
                'status', e.status,
                'priority', e.priority,
                'calendar_id', e.calendar_id,
                'category_id', e.category_id,
                'similarity', 1 - (e.embedding <=> search_vector),
                'created_at', e.created_at
            ) ORDER BY (e.embedding <=> search_vector)
        ) as events,
        (SELECT COUNT(*) FROM calendar_events e WHERE 
            e.calendar_id IN (SELECT id FROM calendars WHERE owner_id = auth.uid() OR is_public = true)
            AND (filter_calendars = '{}' OR e.calendar_id = ANY(filter_calendars))
            AND (filter_categories = '{}' OR e.category_id = ANY(filter_categories))
            AND (filter_start_time IS NULL OR e.start_time >= filter_start_time)
            AND (filter_end_time IS NULL OR e.end_time <= filter_end_time)
            AND e.embedding IS NOT NULL
            AND (search_query = '' OR e.search_vector @@ plainto_tsquery('english', search_query))
        ) as total,
        EXTRACT(EPOCH FROM (clock_timestamp() - start_time)) as search_time
    FROM calendar_events e
    WHERE 
        e.calendar_id IN (SELECT id FROM calendars WHERE owner_id = auth.uid() OR is_public = true)
        AND (filter_calendars = '{}' OR e.calendar_id = ANY(filter_calendars))
        AND (filter_categories = '{}' OR e.category_id = ANY(filter_categories))
        AND (filter_start_time IS NULL OR e.start_time >= filter_start_time)
        AND (filter_end_time IS NULL OR e.end_time <= filter_end_time)
        AND e.embedding IS NOT NULL
        AND (search_query = '' OR e.search_vector @@ plainto_tsquery('english', search_query))
    ORDER BY (e.embedding <=> search_vector)
    LIMIT limit_count
    OFFSET offset_count;
    
    RETURN;
END;
$$ LANGUAGE plpgsql;

-- Function for intelligent scheduling suggestions
CREATE OR REPLACE FUNCTION get_scheduling_suggestions(
    request_id uuid,
    algorithm text DEFAULT 'hybrid',
    limit_count integer DEFAULT 10
)
RETURNS TABLE(
    suggestions jsonb
) AS $$
BEGIN
    RETURN QUERY
    WITH request_data AS (
        SELECT * FROM scheduling_requests WHERE id = request_id
    ),
    attendee_availability AS (
        SELECT 
            ua.user_id,
            ua.start_time,
            ua.end_time,
            ua.timezone
        FROM user_availability ua
        WHERE ua.user_id = ANY((SELECT attendees FROM request_data))
        AND ua.date >= CURRENT_DATE
        AND ua.date <= CURRENT_DATE + INTERVAL '30 days'
    ),
    existing_events AS (
        SELECT 
            e.start_time,
            e.end_time,
            e.calendar_id
        FROM calendar_events e
        WHERE e.created_by = ANY((SELECT attendees FROM request_data))
        OR e.id IN (
            SELECT event_id FROM event_attendees 
            WHERE user_id = ANY((SELECT attendees FROM request_data))
            AND response_status = 'accepted'
        )
        AND e.start_time >= CURRENT_DATE
        AND e.start_time <= CURRENT_DATE + INTERVAL '30 days'
        AND e.status != 'cancelled'
    )
    SELECT jsonb_agg(
        jsonb_build_object(
            'start_time', ts.start_time,
            'end_time', ts.end_time,
            'score', ts.score,
            'reasoning', ts.reasoning,
            'conflicts', ts.conflicts,
            'algorithm', algorithm
        )
    ) as suggestions
    FROM generate_suggestions(
        (SELECT duration FROM request_data),
        (SELECT attendees FROM request_data),
        (SELECT required_attendees FROM request_data),
        (SELECT optional_attendees FROM request_data),
        (SELECT preferred_times FROM request_data),
        (SELECT constraints FROM request_data),
        attendee_availability,
        existing_events,
        algorithm
    ) ts
    ORDER BY ts.score DESC
    LIMIT limit_count;
    
    RETURN;
END;
$$ LANGUAGE plpgsql;

-- Function for conflict detection and resolution
CREATE OR REPLACE FUNCTION detect_calendar_conflicts(
    event_start_time timestamp,
    event_end_time timestamp,
    event_calendar_id uuid,
    attendee_emails text[] DEFAULT '{}',
    exclude_event_id uuid DEFAULT NULL
)
RETURNS TABLE(
    conflicts jsonb
) AS $$
BEGIN
    RETURN QUERY
    SELECT jsonb_agg(
        jsonb_build_object(
            'event_id', e.id,
            'title', e.title,
            'start_time', e.start_time,
            'end_time', e.end_time,
            'conflict_type', 
                CASE 
                    WHEN (e.start_time < event_end_time AND e.end_time > event_start_time) THEN 'time_conflict'
                    WHEN e.calendar_id = event_calendar_id THEN 'double_booking'
                    ELSE 'attendee_conflict'
                END,
            'severity',
                CASE 
                    WHEN e.priority = 'urgent' THEN 'critical'
                    WHEN e.priority = 'high' THEN 'high'
                    WHEN e.priority = 'normal' THEN 'medium'
                    ELSE 'low'
                END,
            'suggested_resolution',
                CASE 
                    WHEN e.priority = 'urgent' THEN 'reschedule_new'
                    WHEN e.priority = 'high' THEN 'reschedule_new'
                    WHEN e.created_by = auth.uid() THEN 'reschedule_existing'
                    ELSE 'manual'
                END
        )
    ) as conflicts
    FROM calendar_events e
    WHERE 
        e.id != COALESCE(exclude_event_id, '00000000-0000-0000-0000-000000000000'::uuid)
        AND e.status != 'cancelled'
        AND (
            -- Time conflict
            (e.start_time < event_end_time AND e.end_time > event_start_time)
            OR
            -- Attendee conflict
            EXISTS (
                SELECT 1 FROM event_attendees ea 
                WHERE ea.event_id = e.id 
                AND ea.email = ANY(attendee_emails)
                AND ea.response_status = 'accepted'
            )
        )
        AND (
            -- User can see conflicting events
            e.calendar_id IN (
                SELECT id FROM calendars 
                WHERE owner_id = auth.uid() OR
                      id IN (
                          SELECT calendar_id FROM calendar_permissions 
                          WHERE user_id = auth.uid() AND permission IN ('view', 'create', 'edit', 'delete', 'admin')
                      )
            )
        );
    
    RETURN;
END;
$$ LANGUAGE plpgsql;

-- Function for calendar analytics aggregation
CREATE OR REPLACE FUNCTION update_calendar_analytics()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO calendar_analytics (
        user_id,
        period,
        period_start,
        period_end,
        total_events,
        events_by_category,
        events_by_type,
        time_spent_in_meetings,
        average_meeting_duration,
        conflict_rate,
        attendance_rate,
        response_rate,
        cancellation_rate,
        rescheduling_rate,
        productivity_score,
        work_life_balance_score
    )
    SELECT 
        NEW.created_by,
        'monthly',
        DATE_TRUNC('month', NEW.start_time),
        DATE_TRUNC('month', NEW.start_time) + INTERVAL '1 month' - INTERVAL '1 day',
        COUNT(*)::integer,
        jsonb_object_agg(COALESCE(cc.name, 'uncategorized'), COUNT(*)::integer),
        jsonb_object_agg(
            CASE 
                WHEN NEW.all_day THEN 'all_day'
                WHEN EXTRACT(HOUR FROM NEW.start_time) < 12 THEN 'morning'
                WHEN EXTRACT(HOUR FROM NEW.start_time) < 17 THEN 'afternoon'
                ELSE 'evening'
            END, 
            COUNT(*)::integer
        ),
        SUM(EXTRACT(EPOCH FROM (NEW.end_time - NEW.start_time))/60)::integer,
        AVG(EXTRACT(EPOCH FROM (NEW.end_time - NEW.start_time))/60)::integer,
        (SELECT COUNT(*)::decimal / COUNT(*)::decimal * 100 
         FROM calendar_conflicts 
         WHERE event_id = NEW.id AND severity IN ('high', 'critical'))::decimal(5,2),
        (SELECT AVG(CASE WHEN response_status = 'accepted' THEN 1 ELSE 0 END) * 100 
         FROM event_attendees 
         WHERE event_id = NEW.id)::decimal(5,2),
        (SELECT AVG(CASE WHEN response_status != 'needsAction' THEN 1 ELSE 0 END) * 100 
         FROM event_attendees 
         WHERE event_id = NEW.id)::decimal(5,2),
        (SELECT COUNT(*)::decimal / COUNT(*)::decimal * 100 
         FROM calendar_events 
         WHERE created_by = NEW.created_by 
         AND status = 'cancelled' 
         AND DATE_TRUNC('month', start_time) = DATE_TRUNC('month', NEW.start_time))::decimal(5,2),
        (SELECT COUNT(*)::decimal / COUNT(*)::decimal * 100 
         FROM calendar_events 
         WHERE created_by = NEW.created_by 
         AND id != NEW.id 
         AND DATE_TRUNC('month', start_time) = DATE_TRUNC('month', NEW.start_time)
         AND updated_at > created_at)::decimal(5,2),
        -- Productivity score based on meeting efficiency and completion rate
        LEAST(100, (
            (SELECT AVG(CASE WHEN response_status = 'accepted' THEN 1 ELSE 0 END) * 50 
             FROM event_attendees 
             WHERE event_id = NEW.id) +
            (SELECT AVG(CASE WHEN status = 'confirmed' THEN 1 ELSE 0 END) * 50 
             FROM calendar_events 
             WHERE created_by = NEW.created_by 
             AND DATE_TRUNC('month', start_time) = DATE_TRUNC('month', NEW.start_time))
        ))::decimal(5,2),
        -- Work-life balance based on meeting hours outside working hours
        LEAST(100, (
            100 - (SELECT COUNT(*) * 10 
                   FROM calendar_events 
                   WHERE created_by = NEW.created_by 
                   AND DATE_TRUNC('month', start_time) = DATE_TRUNC('month', NEW.start_time)
                   AND (EXTRACT(HOUR FROM start_time) < 9 OR EXTRACT(HOUR FROM start_time) > 17)
                   AND all_day = false)
        ))::decimal(5,2)
    FROM calendar_events e
    LEFT JOIN calendar_categories cc ON e.category_id = cc.id
    WHERE e.created_by = NEW.created_by
    AND DATE_TRUNC('month', e.start_time) = DATE_TRUNC('month', NEW.start_time)
    GROUP BY e.created_by, DATE_TRUNC('month', e.start_time)
    ON CONFLICT (user_id, period, period_start) 
    DO UPDATE SET
        total_events = EXCLUDED.total_events,
        events_by_category = EXCLUDED.events_by_category,
        events_by_type = EXCLUDED.events_by_type,
        time_spent_in_meetings = EXCLUDED.time_spent_in_meetings,
        average_meeting_duration = EXCLUDED.average_meeting_duration,
        conflict_rate = EXCLUDED.conflict_rate,
        attendance_rate = EXCLUDED.attendance_rate,
        response_rate = EXCLUDED.response_rate,
        cancellation_rate = EXCLUDED.cancellation_rate,
        rescheduling_rate = EXCLUDED.rescheduling_rate,
        productivity_score = EXCLUDED.productivity_score,
        work_life_balance_score = EXCLUDED.work_life_balance_score,
        generated_at = NOW();
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_calendar_analytics
    AFTER INSERT OR UPDATE ON calendar_events
    FOR EACH ROW EXECUTE FUNCTION update_calendar_analytics();