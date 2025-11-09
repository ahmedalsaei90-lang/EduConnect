import { createSlice, createAsyncThunk, PayloadAction } from '@reduxjs/toolkit';

import { supabase } from '@/lib/supabase';

export interface Classroom {
  id: string;
  name: string;
  subject: string;
  description: string;
  teacher_id: string;
  teacher_name?: string;
  grade_level: string;
  schedule?: {
    day: string;
    start_time: string;
    end_time: string;
  }[];
  is_active: boolean;
  participant_count?: number;
  created_at: string;
}

export interface ClassroomParticipant {
  id: string;
  classroom_id: string;
  user_id: string;
  role: 'teacher' | 'student';
  user_email?: string;
  joined_at: string;
}

interface ClassroomState {
  classrooms: Classroom[];
  currentClassroom: Classroom | null;
  participants: ClassroomParticipant[];
  loading: boolean;
  error: string | null;
  isLiveClassActive: boolean;
}

const initialState: ClassroomState = {
  classrooms: [],
  currentClassroom: null,
  participants: [],
  loading: false,
  error: null,
  isLiveClassActive: false,
};

// Async thunks
export const fetchClassrooms = createAsyncThunk(
  'classroom/fetchClassrooms',
  async (_, { rejectWithValue }) => {
    try {
      const { data, error } = await supabase
        .from('classrooms')
        .select('*, teacher:users!teacher_id(email)')
        .order('created_at', { ascending: false });

      if (error) throw error;

      return data.map((classroom) => ({
        ...classroom,
        teacher_name: classroom.teacher?.email || 'Unknown',
      }));
    } catch (error: unknown) {
      return rejectWithValue(
        error instanceof Error ? error.message : 'Failed to fetch classrooms'
      );
    }
  }
);

export const fetchClassroomById = createAsyncThunk(
  'classroom/fetchClassroomById',
  async (classroomId: string, { rejectWithValue }) => {
    try {
      const { data, error } = await supabase
        .from('classrooms')
        .select('*, teacher:users!teacher_id(email)')
        .eq('id', classroomId)
        .single();

      if (error) throw error;

      return {
        ...data,
        teacher_name: data.teacher?.email || 'Unknown',
      };
    } catch (error: unknown) {
      return rejectWithValue(
        error instanceof Error ? error.message : 'Failed to fetch classroom'
      );
    }
  }
);

export const fetchClassroomParticipants = createAsyncThunk(
  'classroom/fetchParticipants',
  async (classroomId: string, { rejectWithValue }) => {
    try {
      const { data, error } = await supabase
        .from('classroom_participants')
        .select('*, user:users(email)')
        .eq('classroom_id', classroomId);

      if (error) throw error;

      return data.map((participant) => ({
        ...participant,
        user_email: participant.user?.email || 'Unknown',
      }));
    } catch (error: unknown) {
      return rejectWithValue(
        error instanceof Error ? error.message : 'Failed to fetch participants'
      );
    }
  }
);

export const joinClassroom = createAsyncThunk(
  'classroom/joinClassroom',
  async (
    { classroomId, userId }: { classroomId: string; userId: string },
    { rejectWithValue }
  ) => {
    try {
      const { data, error } = await supabase
        .from('classroom_participants')
        .insert({
          classroom_id: classroomId,
          user_id: userId,
          role: 'student',
        })
        .select()
        .single();

      if (error) throw error;

      return data;
    } catch (error: unknown) {
      return rejectWithValue(
        error instanceof Error ? error.message : 'Failed to join classroom'
      );
    }
  }
);

export const createClassroom = createAsyncThunk(
  'classroom/createClassroom',
  async (
    classroom: Omit<Classroom, 'id' | 'created_at' | 'participant_count'>,
    { rejectWithValue }
  ) => {
    try {
      const { data, error } = await supabase
        .from('classrooms')
        .insert(classroom)
        .select()
        .single();

      if (error) throw error;

      return data;
    } catch (error: unknown) {
      return rejectWithValue(
        error instanceof Error ? error.message : 'Failed to create classroom'
      );
    }
  }
);

// Slice
const classroomSlice = createSlice({
  name: 'classroom',
  initialState,
  reducers: {
    setCurrentClassroom: (state, action: PayloadAction<Classroom | null>) => {
      state.currentClassroom = action.payload;
    },
    setLiveClassActive: (state, action: PayloadAction<boolean>) => {
      state.isLiveClassActive = action.payload;
    },
    clearError: (state) => {
      state.error = null;
    },
  },
  extraReducers: (builder) => {
    builder
      // Fetch classrooms
      .addCase(fetchClassrooms.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(fetchClassrooms.fulfilled, (state, action) => {
        state.loading = false;
        state.classrooms = action.payload;
      })
      .addCase(fetchClassrooms.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload as string;
      })
      // Fetch classroom by ID
      .addCase(fetchClassroomById.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(fetchClassroomById.fulfilled, (state, action) => {
        state.loading = false;
        state.currentClassroom = action.payload;
      })
      .addCase(fetchClassroomById.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload as string;
      })
      // Fetch participants
      .addCase(fetchClassroomParticipants.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(fetchClassroomParticipants.fulfilled, (state, action) => {
        state.loading = false;
        state.participants = action.payload;
      })
      .addCase(fetchClassroomParticipants.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload as string;
      })
      // Join classroom
      .addCase(joinClassroom.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(joinClassroom.fulfilled, (state, action) => {
        state.loading = false;
        state.participants.push(action.payload);
      })
      .addCase(joinClassroom.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload as string;
      })
      // Create classroom
      .addCase(createClassroom.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(createClassroom.fulfilled, (state, action) => {
        state.loading = false;
        state.classrooms.unshift(action.payload);
      })
      .addCase(createClassroom.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload as string;
      });
  },
});

export const { setCurrentClassroom, setLiveClassActive, clearError } =
  classroomSlice.actions;

export default classroomSlice.reducer;
