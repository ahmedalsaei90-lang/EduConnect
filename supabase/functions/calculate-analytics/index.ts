/* eslint-disable import/no-unresolved */
// Edge Function: Calculate Analytics
// Calculates analytics data for students, classrooms, and teachers
// Note: Uses Deno imports which ESLint cannot resolve

import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

interface AnalyticsRequest {
  type: 'student' | 'classroom' | 'teacher' | 'overall';
  id?: string; // student_id, classroom_id, or teacher_id
  start_date?: string;
  end_date?: string;
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      {
        global: {
          headers: { Authorization: req.headers.get('Authorization')! },
        },
      }
    );

    const requestData: AnalyticsRequest = await req.json();
    const { type, id, start_date, end_date } = requestData;

    let analytics = {};

    switch (type) {
      case 'student': {
        if (!id) throw new Error('Student ID required');

        // Get student submissions
        const { data: submissions } = await supabaseClient
          .from('submissions')
          .select('*, assignment:assignments(total_points, classroom_id)')
          .eq('student_id', id)
          .gte('submitted_at', start_date || '2000-01-01')
          .lte('submitted_at', end_date || '2100-12-31');

        const totalSubmissions = submissions?.length || 0;
        const gradedSubmissions = submissions?.filter((s) => s.grade !== null) || [];
        const averageGrade =
          gradedSubmissions.reduce((sum, s) => sum + (s.grade || 0), 0) /
          (gradedSubmissions.length || 1);

        // Get student activity
        const { data: activity } = await supabaseClient
          .from('activity_log')
          .select('type')
          .eq('user_id', id)
          .gte('created_at', start_date || '2000-01-01')
          .lte('created_at', end_date || '2100-12-31');

        analytics = {
          total_submissions: totalSubmissions,
          graded_submissions: gradedSubmissions.length,
          average_grade: Math.round(averageGrade * 100) / 100,
          completion_rate: (gradedSubmissions.length / (totalSubmissions || 1)) * 100,
          activity_count: activity?.length || 0,
          activity_breakdown: activity?.reduce((acc: Record<string, number>, a) => {
            acc[a.type] = (acc[a.type] || 0) + 1;
            return acc;
          }, {}),
        };
        break;
      }

      case 'classroom': {
        if (!id) throw new Error('Classroom ID required');

        // Get classroom participants
        const { data: participants } = await supabaseClient
          .from('classroom_participants')
          .select('user_id, role')
          .eq('classroom_id', id);

        // Get classroom assignments
        const { data: assignments } = await supabaseClient
          .from('assignments')
          .select('id, status')
          .eq('classroom_id', id);

        // Get all submissions for classroom assignments
        const assignmentIds = assignments?.map((a) => a.id) || [];
        const { data: submissions } = await supabaseClient
          .from('submissions')
          .select('grade, status')
          .in('assignment_id', assignmentIds);

        const studentCount =
          participants?.filter((p) => p.role === 'student').length || 0;
        const averageGrade =
          submissions
            ?.filter((s) => s.grade !== null)
            .reduce((sum, s) => sum + (s.grade || 0), 0) /
          (submissions?.filter((s) => s.grade !== null).length || 1);

        analytics = {
          participant_count: participants?.length || 0,
          student_count: studentCount,
          assignment_count: assignments?.length || 0,
          published_assignments:
            assignments?.filter((a) => a.status === 'published').length || 0,
          submission_count: submissions?.length || 0,
          graded_submissions:
            submissions?.filter((s) => s.status === 'graded').length || 0,
          average_grade: Math.round(averageGrade * 100) / 100,
        };
        break;
      }

      case 'teacher': {
        if (!id) throw new Error('Teacher ID required');

        // Get teacher's classrooms
        const { data: classrooms } = await supabaseClient
          .from('classrooms')
          .select('id')
          .eq('teacher_id', id);

        const classroomIds = classrooms?.map((c) => c.id) || [];

        // Get total students across all classrooms
        const { data: participants } = await supabaseClient
          .from('classroom_participants')
          .select('user_id')
          .in('classroom_id', classroomIds)
          .eq('role', 'student');

        // Get total assignments
        const { data: assignments } = await supabaseClient
          .from('assignments')
          .select('id, status')
          .in('classroom_id', classroomIds);

        // Get submissions needing grading
        const { data: submissions } = await supabaseClient
          .from('submissions')
          .select('status')
          .in('assignment_id', assignments?.map((a) => a.id) || []);

        analytics = {
          classroom_count: classrooms?.length || 0,
          total_students: participants?.length || 0,
          total_assignments: assignments?.length || 0,
          active_assignments:
            assignments?.filter((a) => a.status === 'published').length || 0,
          pending_grading:
            submissions?.filter((s) => s.status === 'submitted').length || 0,
        };
        break;
      }

      case 'overall': {
        // Get overall platform statistics
        const { count: userCount } = await supabaseClient
          .from('profiles')
          .select('*', { count: 'exact', head: true });

        const { count: classroomCount } = await supabaseClient
          .from('classrooms')
          .select('*', { count: 'exact', head: true });

        const { count: assignmentCount } = await supabaseClient
          .from('assignments')
          .select('*', { count: 'exact', head: true });

        const { count: submissionCount } = await supabaseClient
          .from('submissions')
          .select('*', { count: 'exact', head: true });

        analytics = {
          total_users: userCount || 0,
          total_classrooms: classroomCount || 0,
          total_assignments: assignmentCount || 0,
          total_submissions: submissionCount || 0,
        };
        break;
      }
    }

    return new Response(
      JSON.stringify({
        success: true,
        type,
        analytics,
      }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 200,
      }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({
        success: false,
        error: error instanceof Error ? error.message : 'Unknown error',
      }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 400,
      }
    );
  }
});
