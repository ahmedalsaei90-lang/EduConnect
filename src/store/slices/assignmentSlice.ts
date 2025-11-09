import { createSlice, createAsyncThunk, PayloadAction } from '@reduxjs/toolkit';

import { supabase } from '@/lib/supabase';

export interface Assignment {
  id: string;
  classroom_id: string;
  title: string;
  description: string;
  due_date: string;
  total_points: number;
  status: 'draft' | 'published' | 'closed';
  attachment_url?: string;
  classroom_name?: string;
  created_at: string;
}

export interface Submission {
  id: string;
  assignment_id: string;
  student_id: string;
  student_email?: string;
  content: string;
  attachment_url?: string;
  status: 'submitted' | 'graded' | 'returned';
  grade?: number;
  feedback?: string;
  submitted_at: string;
  graded_at?: string;
}

interface AssignmentState {
  assignments: Assignment[];
  currentAssignment: Assignment | null;
  submissions: Submission[];
  currentSubmission: Submission | null;
  loading: boolean;
  error: string | null;
}

const initialState: AssignmentState = {
  assignments: [],
  currentAssignment: null,
  submissions: [],
  currentSubmission: null,
  loading: false,
  error: null,
};

// Async thunks
export const fetchAssignments = createAsyncThunk(
  'assignment/fetchAssignments',
  async (classroomId?: string, { rejectWithValue }) => {
    try {
      let query = supabase
        .from('assignments')
        .select('*, classroom:classrooms(name)')
        .order('due_date', { ascending: false });

      if (classroomId) {
        query = query.eq('classroom_id', classroomId);
      }

      const { data, error } = await query;

      if (error) throw error;

      return data.map((assignment) => ({
        ...assignment,
        classroom_name: assignment.classroom?.name || 'Unknown',
      }));
    } catch (error: unknown) {
      return rejectWithValue(
        error instanceof Error ? error.message : 'Failed to fetch assignments'
      );
    }
  }
);

export const fetchAssignmentById = createAsyncThunk(
  'assignment/fetchAssignmentById',
  async (assignmentId: string, { rejectWithValue }) => {
    try {
      const { data, error } = await supabase
        .from('assignments')
        .select('*, classroom:classrooms(name)')
        .eq('id', assignmentId)
        .single();

      if (error) throw error;

      return {
        ...data,
        classroom_name: data.classroom?.name || 'Unknown',
      };
    } catch (error: unknown) {
      return rejectWithValue(
        error instanceof Error ? error.message : 'Failed to fetch assignment'
      );
    }
  }
);

export const createAssignment = createAsyncThunk(
  'assignment/createAssignment',
  async (
    assignment: Omit<Assignment, 'id' | 'created_at' | 'classroom_name'>,
    { rejectWithValue }
  ) => {
    try {
      const { data, error } = await supabase
        .from('assignments')
        .insert(assignment)
        .select()
        .single();

      if (error) throw error;

      return data;
    } catch (error: unknown) {
      return rejectWithValue(
        error instanceof Error ? error.message : 'Failed to create assignment'
      );
    }
  }
);

export const updateAssignment = createAsyncThunk(
  'assignment/updateAssignment',
  async (
    { id, updates }: { id: string; updates: Partial<Assignment> },
    { rejectWithValue }
  ) => {
    try {
      const { data, error } = await supabase
        .from('assignments')
        .update(updates)
        .eq('id', id)
        .select()
        .single();

      if (error) throw error;

      return data;
    } catch (error: unknown) {
      return rejectWithValue(
        error instanceof Error ? error.message : 'Failed to update assignment'
      );
    }
  }
);

export const fetchSubmissions = createAsyncThunk(
  'assignment/fetchSubmissions',
  async (assignmentId: string, { rejectWithValue }) => {
    try {
      const { data, error } = await supabase
        .from('submissions')
        .select('*, student:users(email)')
        .eq('assignment_id', assignmentId);

      if (error) throw error;

      return data.map((submission) => ({
        ...submission,
        student_email: submission.student?.email || 'Unknown',
      }));
    } catch (error: unknown) {
      return rejectWithValue(
        error instanceof Error ? error.message : 'Failed to fetch submissions'
      );
    }
  }
);

export const submitAssignment = createAsyncThunk(
  'assignment/submitAssignment',
  async (
    submission: Omit<Submission, 'id' | 'submitted_at' | 'student_email'>,
    { rejectWithValue }
  ) => {
    try {
      const { data, error } = await supabase
        .from('submissions')
        .insert({
          ...submission,
          submitted_at: new Date().toISOString(),
        })
        .select()
        .single();

      if (error) throw error;

      return data;
    } catch (error: unknown) {
      return rejectWithValue(
        error instanceof Error ? error.message : 'Failed to submit assignment'
      );
    }
  }
);

export const gradeSubmission = createAsyncThunk(
  'assignment/gradeSubmission',
  async (
    { id, grade, feedback }: { id: string; grade: number; feedback?: string },
    { rejectWithValue }
  ) => {
    try {
      const { data, error } = await supabase
        .from('submissions')
        .update({
          grade,
          feedback,
          status: 'graded',
          graded_at: new Date().toISOString(),
        })
        .eq('id', id)
        .select()
        .single();

      if (error) throw error;

      return data;
    } catch (error: unknown) {
      return rejectWithValue(
        error instanceof Error ? error.message : 'Failed to grade submission'
      );
    }
  }
);

// Slice
const assignmentSlice = createSlice({
  name: 'assignment',
  initialState,
  reducers: {
    setCurrentAssignment: (state, action: PayloadAction<Assignment | null>) => {
      state.currentAssignment = action.payload;
    },
    setCurrentSubmission: (state, action: PayloadAction<Submission | null>) => {
      state.currentSubmission = action.payload;
    },
    clearError: (state) => {
      state.error = null;
    },
  },
  extraReducers: (builder) => {
    builder
      // Fetch assignments
      .addCase(fetchAssignments.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(fetchAssignments.fulfilled, (state, action) => {
        state.loading = false;
        state.assignments = action.payload;
      })
      .addCase(fetchAssignments.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload as string;
      })
      // Fetch assignment by ID
      .addCase(fetchAssignmentById.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(fetchAssignmentById.fulfilled, (state, action) => {
        state.loading = false;
        state.currentAssignment = action.payload;
      })
      .addCase(fetchAssignmentById.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload as string;
      })
      // Create assignment
      .addCase(createAssignment.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(createAssignment.fulfilled, (state, action) => {
        state.loading = false;
        state.assignments.unshift(action.payload);
      })
      .addCase(createAssignment.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload as string;
      })
      // Update assignment
      .addCase(updateAssignment.fulfilled, (state, action) => {
        const index = state.assignments.findIndex((a) => a.id === action.payload.id);
        if (index !== -1) {
          state.assignments[index] = action.payload;
        }
        if (state.currentAssignment?.id === action.payload.id) {
          state.currentAssignment = action.payload;
        }
      })
      // Fetch submissions
      .addCase(fetchSubmissions.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(fetchSubmissions.fulfilled, (state, action) => {
        state.loading = false;
        state.submissions = action.payload;
      })
      .addCase(fetchSubmissions.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload as string;
      })
      // Submit assignment
      .addCase(submitAssignment.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(submitAssignment.fulfilled, (state, action) => {
        state.loading = false;
        state.submissions.push(action.payload);
      })
      .addCase(submitAssignment.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload as string;
      })
      // Grade submission
      .addCase(gradeSubmission.fulfilled, (state, action) => {
        const index = state.submissions.findIndex((s) => s.id === action.payload.id);
        if (index !== -1) {
          state.submissions[index] = action.payload;
        }
      });
  },
});

export const { setCurrentAssignment, setCurrentSubmission, clearError } =
  assignmentSlice.actions;

export default assignmentSlice.reducer;
