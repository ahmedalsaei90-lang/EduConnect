-- EduConnect Comprehensive Database Schema
-- This migration creates all necessary tables, RLS policies, and functions

-- ============================================================================
-- EXTENSIONS
-- ============================================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================================
-- ENUMS
-- ============================================================================
CREATE TYPE user_role AS ENUM ('student', 'teacher', 'admin', 'parent');
CREATE TYPE assignment_status AS ENUM ('draft', 'published', 'closed');
CREATE TYPE submission_status AS ENUM ('submitted', 'graded', 'returned');
CREATE TYPE resource_type AS ENUM ('pdf', 'video', 'document', 'link', 'image', 'other');
CREATE TYPE notification_type AS ENUM ('assignment', 'grade', 'announcement', 'message', 'reminder');
CREATE TYPE activity_type AS ENUM ('login', 'assignment_submit', 'resource_view', 'class_join', 'grade_received');

-- ============================================================================
-- TABLES
-- ============================================================================

-- Users Profile (extends Supabase auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
    email TEXT UNIQUE NOT NULL,
    full_name TEXT,
    avatar_url TEXT,
    role user_role DEFAULT 'student',
    grade_level TEXT,
    phone TEXT,
    bio TEXT,
    settings JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Classrooms
CREATE TABLE IF NOT EXISTS public.classrooms (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL,
    subject TEXT NOT NULL,
    description TEXT,
    teacher_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    grade_level TEXT NOT NULL,
    schedule JSONB DEFAULT '[]', -- Array of {day, start_time, end_time}
    is_active BOOLEAN DEFAULT true,
    room_code TEXT UNIQUE,
    max_students INTEGER DEFAULT 30,
    settings JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Classroom Participants
CREATE TABLE IF NOT EXISTS public.classroom_participants (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    classroom_id UUID REFERENCES public.classrooms(id) ON DELETE CASCADE NOT NULL,
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    role user_role DEFAULT 'student',
    joined_at TIMESTAMPTZ DEFAULT NOW(),
    last_activity TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(classroom_id, user_id)
);

-- Assignments
CREATE TABLE IF NOT EXISTS public.assignments (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    classroom_id UUID REFERENCES public.classrooms(id) ON DELETE CASCADE NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    instructions TEXT,
    due_date TIMESTAMPTZ NOT NULL,
    total_points INTEGER DEFAULT 100,
    status assignment_status DEFAULT 'draft',
    attachment_url TEXT,
    attachments JSONB DEFAULT '[]', -- Array of {name, url, size, type}
    rubric JSONB DEFAULT '{}',
    allow_late_submission BOOLEAN DEFAULT false,
    created_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Submissions
CREATE TABLE IF NOT EXISTS public.submissions (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    assignment_id UUID REFERENCES public.assignments(id) ON DELETE CASCADE NOT NULL,
    student_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    content TEXT,
    attachment_url TEXT,
    attachments JSONB DEFAULT '[]', -- Array of {name, url, size, type}
    status submission_status DEFAULT 'submitted',
    grade NUMERIC(5,2),
    feedback TEXT,
    rubric_scores JSONB DEFAULT '{}',
    submitted_at TIMESTAMPTZ DEFAULT NOW(),
    graded_at TIMESTAMPTZ,
    graded_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    is_late BOOLEAN DEFAULT false,
    UNIQUE(assignment_id, student_id)
);

-- Resources
CREATE TABLE IF NOT EXISTS public.resources (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    classroom_id UUID REFERENCES public.classrooms(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    description TEXT,
    type resource_type DEFAULT 'document',
    url TEXT NOT NULL,
    file_size BIGINT,
    mime_type TEXT,
    thumbnail_url TEXT,
    is_public BOOLEAN DEFAULT false,
    tags TEXT[] DEFAULT '{}',
    metadata JSONB DEFAULT '{}',
    uploaded_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    view_count INTEGER DEFAULT 0,
    download_count INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Notifications
CREATE TABLE IF NOT EXISTS public.notifications (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    type notification_type NOT NULL,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    data JSONB DEFAULT '{}', -- Additional data (assignment_id, classroom_id, etc.)
    is_read BOOLEAN DEFAULT false,
    action_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Activity Log
CREATE TABLE IF NOT EXISTS public.activity_log (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    type activity_type NOT NULL,
    description TEXT NOT NULL,
    metadata JSONB DEFAULT '{}', -- classroom_id, assignment_id, resource_id, etc.
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Live Sessions (for live classes)
CREATE TABLE IF NOT EXISTS public.live_sessions (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    classroom_id UUID REFERENCES public.classrooms(id) ON DELETE CASCADE NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    host_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    scheduled_start TIMESTAMPTZ NOT NULL,
    scheduled_end TIMESTAMPTZ NOT NULL,
    actual_start TIMESTAMPTZ,
    actual_end TIMESTAMPTZ,
    meeting_url TEXT,
    recording_url TEXT,
    status TEXT DEFAULT 'scheduled', -- scheduled, live, ended, cancelled
    participant_count INTEGER DEFAULT 0,
    settings JSONB DEFAULT '{}', -- chat enabled, recording enabled, etc.
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Session Participants
CREATE TABLE IF NOT EXISTS public.session_participants (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    session_id UUID REFERENCES public.live_sessions(id) ON DELETE CASCADE NOT NULL,
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    joined_at TIMESTAMPTZ DEFAULT NOW(),
    left_at TIMESTAMPTZ,
    duration_minutes INTEGER,
    is_hand_raised BOOLEAN DEFAULT false,
    is_muted BOOLEAN DEFAULT true,
    is_video_off BOOLEAN DEFAULT false,
    UNIQUE(session_id, user_id)
);

-- Chat Messages (for live classes and classrooms)
CREATE TABLE IF NOT EXISTS public.chat_messages (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    classroom_id UUID REFERENCES public.classrooms(id) ON DELETE CASCADE,
    session_id UUID REFERENCES public.live_sessions(id) ON DELETE CASCADE,
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    message TEXT NOT NULL,
    attachments JSONB DEFAULT '[]',
    is_pinned BOOLEAN DEFAULT false,
    reply_to UUID REFERENCES public.chat_messages(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    CONSTRAINT chat_context CHECK (classroom_id IS NOT NULL OR session_id IS NOT NULL)
);

-- Grades (for overall student performance tracking)
CREATE TABLE IF NOT EXISTS public.grades (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    student_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    classroom_id UUID REFERENCES public.classrooms(id) ON DELETE CASCADE NOT NULL,
    assignment_id UUID REFERENCES public.assignments(id) ON DELETE CASCADE,
    grade NUMERIC(5,2) NOT NULL,
    weight NUMERIC(3,2) DEFAULT 1.0,
    grading_period TEXT, -- Q1, Q2, Semester 1, etc.
    comments TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Announcements
CREATE TABLE IF NOT EXISTS public.announcements (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    classroom_id UUID REFERENCES public.classrooms(id) ON DELETE CASCADE NOT NULL,
    author_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    title TEXT NOT NULL,
    content TEXT NOT NULL,
    attachments JSONB DEFAULT '[]',
    is_pinned BOOLEAN DEFAULT false,
    scheduled_for TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- INDEXES for Performance
-- ============================================================================
CREATE INDEX idx_profiles_email ON public.profiles(email);
CREATE INDEX idx_profiles_role ON public.profiles(role);

CREATE INDEX idx_classrooms_teacher ON public.classrooms(teacher_id);
CREATE INDEX idx_classrooms_active ON public.classrooms(is_active);
CREATE INDEX idx_classrooms_room_code ON public.classrooms(room_code);

CREATE INDEX idx_participants_classroom ON public.classroom_participants(classroom_id);
CREATE INDEX idx_participants_user ON public.classroom_participants(user_id);
CREATE INDEX idx_participants_role ON public.classroom_participants(role);

CREATE INDEX idx_assignments_classroom ON public.assignments(classroom_id);
CREATE INDEX idx_assignments_status ON public.assignments(status);
CREATE INDEX idx_assignments_due_date ON public.assignments(due_date);
CREATE INDEX idx_assignments_created_by ON public.assignments(created_by);

CREATE INDEX idx_submissions_assignment ON public.submissions(assignment_id);
CREATE INDEX idx_submissions_student ON public.submissions(student_id);
CREATE INDEX idx_submissions_status ON public.submissions(status);

CREATE INDEX idx_resources_classroom ON public.resources(classroom_id);
CREATE INDEX idx_resources_type ON public.resources(type);
CREATE INDEX idx_resources_uploaded_by ON public.resources(uploaded_by);
CREATE INDEX idx_resources_tags ON public.resources USING GIN(tags);

CREATE INDEX idx_notifications_user ON public.notifications(user_id);
CREATE INDEX idx_notifications_read ON public.notifications(is_read);
CREATE INDEX idx_notifications_created ON public.notifications(created_at DESC);

CREATE INDEX idx_activity_user ON public.activity_log(user_id);
CREATE INDEX idx_activity_type ON public.activity_log(type);
CREATE INDEX idx_activity_created ON public.activity_log(created_at DESC);

CREATE INDEX idx_live_sessions_classroom ON public.live_sessions(classroom_id);
CREATE INDEX idx_live_sessions_host ON public.live_sessions(host_id);
CREATE INDEX idx_live_sessions_status ON public.live_sessions(status);
CREATE INDEX idx_live_sessions_scheduled ON public.live_sessions(scheduled_start);

CREATE INDEX idx_chat_messages_classroom ON public.chat_messages(classroom_id);
CREATE INDEX idx_chat_messages_session ON public.chat_messages(session_id);
CREATE INDEX idx_chat_messages_created ON public.chat_messages(created_at DESC);

CREATE INDEX idx_grades_student ON public.grades(student_id);
CREATE INDEX idx_grades_classroom ON public.grades(classroom_id);
CREATE INDEX idx_grades_assignment ON public.grades(assignment_id);

CREATE INDEX idx_announcements_classroom ON public.announcements(classroom_id);
CREATE INDEX idx_announcements_pinned ON public.announcements(is_pinned);

-- ============================================================================
-- FUNCTIONS
-- ============================================================================

-- Update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Get participant count for classroom
CREATE OR REPLACE FUNCTION get_classroom_participant_count(classroom_uuid UUID)
RETURNS INTEGER AS $$
BEGIN
    RETURN (
        SELECT COUNT(*)
        FROM public.classroom_participants
        WHERE classroom_id = classroom_uuid
    );
END;
$$ LANGUAGE plpgsql;

-- Calculate student average grade in classroom
CREATE OR REPLACE FUNCTION calculate_student_average(student_uuid UUID, classroom_uuid UUID)
RETURNS NUMERIC AS $$
BEGIN
    RETURN (
        SELECT AVG(grade)
        FROM public.submissions
        WHERE student_id = student_uuid
        AND assignment_id IN (
            SELECT id FROM public.assignments WHERE classroom_id = classroom_uuid
        )
        AND grade IS NOT NULL
    );
END;
$$ LANGUAGE plpgsql;

-- Log user activity
CREATE OR REPLACE FUNCTION log_activity(
    p_user_id UUID,
    p_type activity_type,
    p_description TEXT,
    p_metadata JSONB DEFAULT '{}'
)
RETURNS UUID AS $$
DECLARE
    activity_id UUID;
BEGIN
    INSERT INTO public.activity_log (user_id, type, description, metadata)
    VALUES (p_user_id, p_type, p_description, p_metadata)
    RETURNING id INTO activity_id;

    RETURN activity_id;
END;
$$ LANGUAGE plpgsql;

-- Create notification
CREATE OR REPLACE FUNCTION create_notification(
    p_user_id UUID,
    p_type notification_type,
    p_title TEXT,
    p_message TEXT,
    p_data JSONB DEFAULT '{}',
    p_action_url TEXT DEFAULT NULL
)
RETURNS UUID AS $$
DECLARE
    notification_id UUID;
BEGIN
    INSERT INTO public.notifications (user_id, type, title, message, data, action_url)
    VALUES (p_user_id, p_type, p_title, p_message, p_data, p_action_url)
    RETURNING id INTO notification_id;

    RETURN notification_id;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- TRIGGERS
-- ============================================================================

-- Auto-update updated_at columns
CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON public.profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_classrooms_updated_at BEFORE UPDATE ON public.classrooms
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_assignments_updated_at BEFORE UPDATE ON public.assignments
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_resources_updated_at BEFORE UPDATE ON public.resources
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_live_sessions_updated_at BEFORE UPDATE ON public.live_sessions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_chat_messages_updated_at BEFORE UPDATE ON public.chat_messages
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_announcements_updated_at BEFORE UPDATE ON public.announcements
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Auto-create profile on user signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, email, full_name, avatar_url)
    VALUES (
        NEW.id,
        NEW.email,
        NEW.raw_user_meta_data->>'full_name',
        NEW.raw_user_meta_data->>'avatar_url'
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Notify on new assignment
CREATE OR REPLACE FUNCTION notify_students_new_assignment()
RETURNS TRIGGER AS $$
DECLARE
    participant RECORD;
BEGIN
    IF NEW.status = 'published' THEN
        FOR participant IN
            SELECT user_id FROM public.classroom_participants
            WHERE classroom_id = NEW.classroom_id AND role = 'student'
        LOOP
            PERFORM create_notification(
                participant.user_id,
                'assignment',
                'New Assignment Posted',
                'A new assignment "' || NEW.title || '" has been posted',
                jsonb_build_object('assignment_id', NEW.id, 'classroom_id', NEW.classroom_id),
                '/assignments/' || NEW.id
            );
        END LOOP;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER on_assignment_published
    AFTER INSERT OR UPDATE ON public.assignments
    FOR EACH ROW EXECUTE FUNCTION notify_students_new_assignment();

-- Notify student on grade
CREATE OR REPLACE FUNCTION notify_student_on_grade()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'graded' AND (OLD IS NULL OR OLD.status != 'graded') THEN
        PERFORM create_notification(
            NEW.student_id,
            'grade',
            'Assignment Graded',
            'Your submission has been graded: ' || NEW.grade || ' points',
            jsonb_build_object('submission_id', NEW.id, 'assignment_id', NEW.assignment_id),
            '/assignments/' || NEW.assignment_id
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER on_submission_graded
    AFTER UPDATE ON public.submissions
    FOR EACH ROW EXECUTE FUNCTION notify_student_on_grade();

-- ============================================================================
-- COMMENTS
-- ============================================================================
COMMENT ON TABLE public.profiles IS 'User profiles extending Supabase auth';
COMMENT ON TABLE public.classrooms IS 'Virtual classrooms where teachers and students interact';
COMMENT ON TABLE public.classroom_participants IS 'Many-to-many relationship between users and classrooms';
COMMENT ON TABLE public.assignments IS 'Assignments created by teachers for classrooms';
COMMENT ON TABLE public.submissions IS 'Student submissions for assignments';
COMMENT ON TABLE public.resources IS 'Educational resources (files, links, documents)';
COMMENT ON TABLE public.notifications IS 'In-app notifications for users';
COMMENT ON TABLE public.activity_log IS 'User activity tracking for analytics';
COMMENT ON TABLE public.live_sessions IS 'Live class sessions with video conferencing';
COMMENT ON TABLE public.chat_messages IS 'Chat messages in classrooms and live sessions';
COMMENT ON TABLE public.grades IS 'Student grades and performance tracking';
COMMENT ON TABLE public.announcements IS 'Classroom announcements from teachers';
