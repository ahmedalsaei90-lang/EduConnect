-- Row Level Security Policies for EduConnect
-- Enable RLS on all tables and define access policies

-- ============================================================================
-- ENABLE RLS
-- ============================================================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.classrooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.classroom_participants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.resources ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activity_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.live_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.session_participants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.grades ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- PROFILES POLICIES
-- ============================================================================

-- Users can view all profiles
CREATE POLICY "Profiles are viewable by authenticated users"
    ON public.profiles FOR SELECT
    TO authenticated
    USING (true);

-- Users can update their own profile
CREATE POLICY "Users can update own profile"
    ON public.profiles FOR UPDATE
    TO authenticated
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

-- Users can insert their own profile (handled by trigger, but allow for manual cases)
CREATE POLICY "Users can insert own profile"
    ON public.profiles FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = id);

-- ============================================================================
-- CLASSROOMS POLICIES
-- ============================================================================

-- Anyone can view active classrooms (for discovery)
CREATE POLICY "Active classrooms are viewable by authenticated users"
    ON public.classrooms FOR SELECT
    TO authenticated
    USING (is_active = true OR teacher_id = auth.uid());

-- Teachers can create classrooms
CREATE POLICY "Teachers can create classrooms"
    ON public.classrooms FOR INSERT
    TO authenticated
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.profiles
            WHERE id = auth.uid() AND role IN ('teacher', 'admin')
        )
    );

-- Teachers can update their own classrooms
CREATE POLICY "Teachers can update own classrooms"
    ON public.classrooms FOR UPDATE
    TO authenticated
    USING (teacher_id = auth.uid())
    WITH CHECK (teacher_id = auth.uid());

-- Teachers can delete their own classrooms
CREATE POLICY "Teachers can delete own classrooms"
    ON public.classrooms FOR DELETE
    TO authenticated
    USING (teacher_id = auth.uid());

-- ============================================================================
-- CLASSROOM_PARTICIPANTS POLICIES
-- ============================================================================

-- Participants can view participants in their classrooms
CREATE POLICY "Participants viewable by classroom members"
    ON public.classroom_participants FOR SELECT
    TO authenticated
    USING (
        classroom_id IN (
            SELECT classroom_id FROM public.classroom_participants
            WHERE user_id = auth.uid()
        )
        OR EXISTS (
            SELECT 1 FROM public.classrooms
            WHERE id = classroom_id AND teacher_id = auth.uid()
        )
    );

-- Students can join classrooms
CREATE POLICY "Students can join classrooms"
    ON public.classroom_participants FOR INSERT
    TO authenticated
    WITH CHECK (user_id = auth.uid());

-- Teachers can add participants to their classrooms
CREATE POLICY "Teachers can add participants to their classrooms"
    ON public.classroom_participants FOR INSERT
    TO authenticated
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.classrooms
            WHERE id = classroom_id AND teacher_id = auth.uid()
        )
    );

-- Users can remove themselves from classrooms
CREATE POLICY "Users can leave classrooms"
    ON public.classroom_participants FOR DELETE
    TO authenticated
    USING (user_id = auth.uid());

-- Teachers can remove participants from their classrooms
CREATE POLICY "Teachers can remove participants from their classrooms"
    ON public.classroom_participants FOR DELETE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.classrooms
            WHERE id = classroom_id AND teacher_id = auth.uid()
        )
    );

-- ============================================================================
-- ASSIGNMENTS POLICIES
-- ============================================================================

-- Students can view assignments in their classrooms
CREATE POLICY "Assignments viewable by classroom members"
    ON public.assignments FOR SELECT
    TO authenticated
    USING (
        status = 'published' AND classroom_id IN (
            SELECT classroom_id FROM public.classroom_participants
            WHERE user_id = auth.uid()
        )
        OR EXISTS (
            SELECT 1 FROM public.classrooms
            WHERE id = classroom_id AND teacher_id = auth.uid()
        )
    );

-- Teachers can create assignments in their classrooms
CREATE POLICY "Teachers can create assignments in their classrooms"
    ON public.assignments FOR INSERT
    TO authenticated
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.classrooms
            WHERE id = classroom_id AND teacher_id = auth.uid()
        )
    );

-- Teachers can update assignments in their classrooms
CREATE POLICY "Teachers can update their assignments"
    ON public.assignments FOR UPDATE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.classrooms
            WHERE id = classroom_id AND teacher_id = auth.uid()
        )
    );

-- Teachers can delete assignments in their classrooms
CREATE POLICY "Teachers can delete their assignments"
    ON public.assignments FOR DELETE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.classrooms
            WHERE id = classroom_id AND teacher_id = auth.uid()
        )
    );

-- ============================================================================
-- SUBMISSIONS POLICIES
-- ============================================================================

-- Students can view their own submissions
CREATE POLICY "Students can view own submissions"
    ON public.submissions FOR SELECT
    TO authenticated
    USING (student_id = auth.uid());

-- Teachers can view submissions for their assignments
CREATE POLICY "Teachers can view submissions for their assignments"
    ON public.submissions FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.assignments a
            JOIN public.classrooms c ON c.id = a.classroom_id
            WHERE a.id = assignment_id AND c.teacher_id = auth.uid()
        )
    );

-- Students can create submissions for published assignments
CREATE POLICY "Students can submit assignments"
    ON public.submissions FOR INSERT
    TO authenticated
    WITH CHECK (
        student_id = auth.uid() AND
        EXISTS (
            SELECT 1 FROM public.assignments a
            JOIN public.classroom_participants cp ON cp.classroom_id = a.classroom_id
            WHERE a.id = assignment_id
            AND a.status = 'published'
            AND cp.user_id = auth.uid()
        )
    );

-- Students can update their own ungraded submissions
CREATE POLICY "Students can update own ungraded submissions"
    ON public.submissions FOR UPDATE
    TO authenticated
    USING (student_id = auth.uid() AND status = 'submitted')
    WITH CHECK (student_id = auth.uid());

-- Teachers can update submissions (for grading)
CREATE POLICY "Teachers can grade submissions"
    ON public.submissions FOR UPDATE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.assignments a
            JOIN public.classrooms c ON c.id = a.classroom_id
            WHERE a.id = assignment_id AND c.teacher_id = auth.uid()
        )
    );

-- ============================================================================
-- RESOURCES POLICIES
-- ============================================================================

-- Public resources viewable by all authenticated users
CREATE POLICY "Public resources viewable by all"
    ON public.resources FOR SELECT
    TO authenticated
    USING (is_public = true);

-- Classroom resources viewable by classroom members
CREATE POLICY "Classroom resources viewable by members"
    ON public.resources FOR SELECT
    TO authenticated
    USING (
        classroom_id IS NULL OR
        classroom_id IN (
            SELECT classroom_id FROM public.classroom_participants
            WHERE user_id = auth.uid()
        )
        OR EXISTS (
            SELECT 1 FROM public.classrooms
            WHERE id = classroom_id AND teacher_id = auth.uid()
        )
    );

-- Teachers can create resources in their classrooms
CREATE POLICY "Teachers can create resources"
    ON public.resources FOR INSERT
    TO authenticated
    WITH CHECK (
        uploaded_by = auth.uid() AND (
            classroom_id IS NULL OR
            EXISTS (
                SELECT 1 FROM public.classrooms
                WHERE id = classroom_id AND teacher_id = auth.uid()
            )
        )
    );

-- Uploaders can update their resources
CREATE POLICY "Uploaders can update their resources"
    ON public.resources FOR UPDATE
    TO authenticated
    USING (uploaded_by = auth.uid())
    WITH CHECK (uploaded_by = auth.uid());

-- Uploaders can delete their resources
CREATE POLICY "Uploaders can delete their resources"
    ON public.resources FOR DELETE
    TO authenticated
    USING (uploaded_by = auth.uid());

-- ============================================================================
-- NOTIFICATIONS POLICIES
-- ============================================================================

-- Users can view their own notifications
CREATE POLICY "Users can view own notifications"
    ON public.notifications FOR SELECT
    TO authenticated
    USING (user_id = auth.uid());

-- Users can update their own notifications (mark as read)
CREATE POLICY "Users can update own notifications"
    ON public.notifications FOR UPDATE
    TO authenticated
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

-- Users can delete their own notifications
CREATE POLICY "Users can delete own notifications"
    ON public.notifications FOR DELETE
    TO authenticated
    USING (user_id = auth.uid());

-- System can create notifications (handled by functions)
CREATE POLICY "System can create notifications"
    ON public.notifications FOR INSERT
    TO authenticated
    WITH CHECK (true);

-- ============================================================================
-- ACTIVITY_LOG POLICIES
-- ============================================================================

-- Users can view their own activity
CREATE POLICY "Users can view own activity"
    ON public.activity_log FOR SELECT
    TO authenticated
    USING (user_id = auth.uid());

-- Admins can view all activity
CREATE POLICY "Admins can view all activity"
    ON public.activity_log FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.profiles
            WHERE id = auth.uid() AND role = 'admin'
        )
    );

-- System can log activity (handled by functions)
CREATE POLICY "System can log activity"
    ON public.activity_log FOR INSERT
    TO authenticated
    WITH CHECK (true);

-- ============================================================================
-- LIVE_SESSIONS POLICIES
-- ============================================================================

-- Classroom members can view sessions
CREATE POLICY "Classroom members can view sessions"
    ON public.live_sessions FOR SELECT
    TO authenticated
    USING (
        classroom_id IN (
            SELECT classroom_id FROM public.classroom_participants
            WHERE user_id = auth.uid()
        )
        OR EXISTS (
            SELECT 1 FROM public.classrooms
            WHERE id = classroom_id AND teacher_id = auth.uid()
        )
    );

-- Teachers can create sessions in their classrooms
CREATE POLICY "Teachers can create sessions"
    ON public.live_sessions FOR INSERT
    TO authenticated
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.classrooms
            WHERE id = classroom_id AND teacher_id = auth.uid()
        )
    );

-- Hosts can update their sessions
CREATE POLICY "Hosts can update sessions"
    ON public.live_sessions FOR UPDATE
    TO authenticated
    USING (host_id = auth.uid())
    WITH CHECK (host_id = auth.uid());

-- ============================================================================
-- SESSION_PARTICIPANTS POLICIES
-- ============================================================================

-- Participants can view other participants in same session
CREATE POLICY "Session participants viewable by session members"
    ON public.session_participants FOR SELECT
    TO authenticated
    USING (
        session_id IN (
            SELECT session_id FROM public.session_participants
            WHERE user_id = auth.uid()
        )
        OR EXISTS (
            SELECT 1 FROM public.live_sessions
            WHERE id = session_id AND host_id = auth.uid()
        )
    );

-- Users can join sessions
CREATE POLICY "Users can join sessions"
    ON public.session_participants FOR INSERT
    TO authenticated
    WITH CHECK (user_id = auth.uid());

-- Users can update their own participation
CREATE POLICY "Users can update own participation"
    ON public.session_participants FOR UPDATE
    TO authenticated
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

-- ============================================================================
-- CHAT_MESSAGES POLICIES
-- ============================================================================

-- Classroom members can view chat in their classrooms
CREATE POLICY "Classroom chat viewable by members"
    ON public.chat_messages FOR SELECT
    TO authenticated
    USING (
        classroom_id IN (
            SELECT classroom_id FROM public.classroom_participants
            WHERE user_id = auth.uid()
        )
        OR session_id IN (
            SELECT session_id FROM public.session_participants
            WHERE user_id = auth.uid()
        )
    );

-- Classroom members can send messages
CREATE POLICY "Classroom members can send messages"
    ON public.chat_messages FOR INSERT
    TO authenticated
    WITH CHECK (
        user_id = auth.uid() AND (
            classroom_id IN (
                SELECT classroom_id FROM public.classroom_participants
                WHERE user_id = auth.uid()
            )
            OR session_id IN (
                SELECT session_id FROM public.session_participants
                WHERE user_id = auth.uid()
            )
        )
    );

-- Users can update their own messages
CREATE POLICY "Users can update own messages"
    ON public.chat_messages FOR UPDATE
    TO authenticated
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

-- Users can delete their own messages
CREATE POLICY "Users can delete own messages"
    ON public.chat_messages FOR DELETE
    TO authenticated
    USING (user_id = auth.uid());

-- ============================================================================
-- GRADES POLICIES
-- ============================================================================

-- Students can view their own grades
CREATE POLICY "Students can view own grades"
    ON public.grades FOR SELECT
    TO authenticated
    USING (student_id = auth.uid());

-- Teachers can view grades in their classrooms
CREATE POLICY "Teachers can view classroom grades"
    ON public.grades FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.classrooms
            WHERE id = classroom_id AND teacher_id = auth.uid()
        )
    );

-- Teachers can create grades in their classrooms
CREATE POLICY "Teachers can create grades"
    ON public.grades FOR INSERT
    TO authenticated
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.classrooms
            WHERE id = classroom_id AND teacher_id = auth.uid()
        )
    );

-- Teachers can update grades in their classrooms
CREATE POLICY "Teachers can update grades"
    ON public.grades FOR UPDATE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.classrooms
            WHERE id = classroom_id AND teacher_id = auth.uid()
        )
    );

-- ============================================================================
-- ANNOUNCEMENTS POLICIES
-- ============================================================================

-- Classroom members can view announcements
CREATE POLICY "Classroom members can view announcements"
    ON public.announcements FOR SELECT
    TO authenticated
    USING (
        classroom_id IN (
            SELECT classroom_id FROM public.classroom_participants
            WHERE user_id = auth.uid()
        )
        OR EXISTS (
            SELECT 1 FROM public.classrooms
            WHERE id = classroom_id AND teacher_id = auth.uid()
        )
    );

-- Teachers can create announcements in their classrooms
CREATE POLICY "Teachers can create announcements"
    ON public.announcements FOR INSERT
    TO authenticated
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.classrooms
            WHERE id = classroom_id AND teacher_id = auth.uid()
        )
    );

-- Teachers can update their announcements
CREATE POLICY "Teachers can update own announcements"
    ON public.announcements FOR UPDATE
    TO authenticated
    USING (author_id = auth.uid())
    WITH CHECK (author_id = auth.uid());

-- Teachers can delete their announcements
CREATE POLICY "Teachers can delete own announcements"
    ON public.announcements FOR DELETE
    TO authenticated
    USING (author_id = auth.uid());

-- ============================================================================
-- HELPER FUNCTIONS FOR RLS
-- ============================================================================

-- Check if user is classroom teacher
CREATE OR REPLACE FUNCTION is_classroom_teacher(classroom_uuid UUID)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.classrooms
        WHERE id = classroom_uuid AND teacher_id = auth.uid()
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Check if user is classroom participant
CREATE OR REPLACE FUNCTION is_classroom_participant(classroom_uuid UUID)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.classroom_participants
        WHERE classroom_id = classroom_uuid AND user_id = auth.uid()
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Check if user has role
CREATE OR REPLACE FUNCTION has_role(required_role user_role)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.profiles
        WHERE id = auth.uid() AND role = required_role
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
