import { useEffect } from 'react';
import { useNavigate, useParams } from 'react-router-dom';

import Button from '@/components/common/Button';
import LoadingSpinner from '@/components/common/LoadingSpinner';
import { useAppDispatch, useAppSelector } from '@/store';
import {
  fetchClassroomById,
  fetchClassroomParticipants,
  joinClassroom,
  setLiveClassActive,
} from '@/store/slices/classroomSlice';

function ClassroomDetail() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const dispatch = useAppDispatch();
  const { currentClassroom, participants, loading, error } = useAppSelector(
    (state) => state.classroom
  );
  const { user } = useAppSelector((state) => state.auth);

  useEffect(() => {
    if (id) {
      dispatch(fetchClassroomById(id));
      dispatch(fetchClassroomParticipants(id));
    }
  }, [dispatch, id]);

  const handleJoinClass = async () => {
    if (id && user?.id) {
      try {
        await dispatch(joinClassroom({ classroomId: id, userId: user.id })).unwrap();
      } catch (err) {
        console.error('Failed to join classroom:', err);
      }
    }
  };

  const handleStartLiveClass = () => {
    dispatch(setLiveClassActive(true));
    navigate(`/classroom/${id}/live`);
  };

  if (loading && !currentClassroom) {
    return (
      <div className="flex min-h-[400px] items-center justify-center">
        <LoadingSpinner />
      </div>
    );
  }

  if (!currentClassroom) {
    return (
      <div className="rounded-lg bg-white p-8 text-center shadow">
        <h2 className="text-xl font-semibold text-gray-900">Classroom not found</h2>
        <p className="mt-2 text-gray-600">
          The classroom you&apos;re looking for doesn&apos;t exist.
        </p>
        <Button
          variant="primary"
          onClick={() => navigate('/classroom')}
          className="mt-4"
        >
          Back to Classrooms
        </Button>
      </div>
    );
  }

  const isParticipant = participants.some((p) => p.user_id === user?.id);
  const isTeacher = currentClassroom.teacher_id === user?.id;

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-start justify-between">
        <div className="flex-1">
          <div className="flex items-center space-x-3">
            <button
              onClick={() => navigate('/classroom')}
              className="text-gray-400 hover:text-gray-600"
            >
              <svg
                className="h-6 w-6"
                fill="none"
                viewBox="0 0 24 24"
                stroke="currentColor"
              >
                <path
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeWidth={2}
                  d="M15 19l-7-7 7-7"
                />
              </svg>
            </button>
            <h1 className="text-3xl font-bold text-gray-900">
              {currentClassroom.name}
            </h1>
            <span
              className={`rounded-full px-3 py-1 text-sm font-medium ${
                currentClassroom.is_active
                  ? 'bg-green-100 text-green-800'
                  : 'bg-gray-100 text-gray-800'
              }`}
            >
              {currentClassroom.is_active ? 'Active' : 'Inactive'}
            </span>
          </div>
          <p className="mt-2 text-lg text-gray-600">{currentClassroom.subject}</p>
        </div>

        {currentClassroom.is_active && (
          <Button variant="primary" size="lg" onClick={handleStartLiveClass}>
            <svg
              className="mr-2 h-5 w-5"
              fill="none"
              viewBox="0 0 24 24"
              stroke="currentColor"
            >
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z"
              />
            </svg>
            {isTeacher ? 'Start Live Class' : 'Join Live Class'}
          </Button>
        )}
      </div>

      {/* Error message */}
      {error && (
        <div className="rounded-md bg-red-50 p-4">
          <p className="text-sm text-red-800">{error}</p>
        </div>
      )}

      <div className="grid gap-6 lg:grid-cols-3">
        {/* Main content */}
        <div className="space-y-6 lg:col-span-2">
          {/* Description */}
          <div className="rounded-lg bg-white p-6 shadow">
            <h2 className="text-lg font-semibold text-gray-900">
              About this classroom
            </h2>
            <p className="mt-3 text-gray-700">
              {currentClassroom.description || 'No description provided.'}
            </p>
          </div>

          {/* Schedule */}
          {currentClassroom.schedule && currentClassroom.schedule.length > 0 && (
            <div className="rounded-lg bg-white p-6 shadow">
              <h2 className="text-lg font-semibold text-gray-900">Class Schedule</h2>
              <div className="mt-4 space-y-3">
                {currentClassroom.schedule.map((schedule, index) => (
                  <div
                    key={index}
                    className="flex items-center justify-between rounded-lg border border-gray-200 p-4"
                  >
                    <div className="flex items-center space-x-3">
                      <div className="flex h-12 w-12 items-center justify-center rounded-lg bg-primary-100 text-primary-600">
                        <span className="text-sm font-semibold">
                          {schedule.day.slice(0, 3)}
                        </span>
                      </div>
                      <div>
                        <p className="font-medium text-gray-900">{schedule.day}</p>
                        <p className="text-sm text-gray-600">
                          {schedule.start_time} - {schedule.end_time}
                        </p>
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          )}

          {/* Participants */}
          <div className="rounded-lg bg-white p-6 shadow">
            <div className="flex items-center justify-between">
              <h2 className="text-lg font-semibold text-gray-900">
                Participants ({participants.length})
              </h2>
              {!isParticipant && !isTeacher && (
                <Button variant="outline" size="sm" onClick={handleJoinClass}>
                  Join Classroom
                </Button>
              )}
            </div>
            <div className="mt-4 space-y-2">
              {participants.length === 0 ? (
                <p className="text-sm text-gray-600">No participants yet</p>
              ) : (
                participants.map((participant) => (
                  <div
                    key={participant.id}
                    className="flex items-center justify-between rounded-lg border border-gray-200 p-3"
                  >
                    <div className="flex items-center space-x-3">
                      <div className="flex h-10 w-10 items-center justify-center rounded-full bg-primary-100 text-primary-600">
                        {participant.user_email?.charAt(0).toUpperCase() || 'U'}
                      </div>
                      <div>
                        <p className="text-sm font-medium text-gray-900">
                          {participant.user_email || 'Unknown User'}
                        </p>
                        <p className="text-xs capitalize text-gray-600">
                          {participant.role}
                        </p>
                      </div>
                    </div>
                  </div>
                ))
              )}
            </div>
          </div>
        </div>

        {/* Sidebar */}
        <div className="space-y-6">
          {/* Info card */}
          <div className="rounded-lg bg-white p-6 shadow">
            <h3 className="text-sm font-semibold text-gray-900">Classroom Info</h3>
            <dl className="mt-4 space-y-3">
              <div>
                <dt className="text-xs text-gray-600">Teacher</dt>
                <dd className="mt-1 text-sm font-medium text-gray-900">
                  {currentClassroom.teacher_name}
                </dd>
              </div>
              <div>
                <dt className="text-xs text-gray-600">Grade Level</dt>
                <dd className="mt-1 text-sm font-medium text-gray-900">
                  Grade {currentClassroom.grade_level}
                </dd>
              </div>
              <div>
                <dt className="text-xs text-gray-600">Subject</dt>
                <dd className="mt-1 text-sm font-medium text-gray-900">
                  {currentClassroom.subject}
                </dd>
              </div>
              <div>
                <dt className="text-xs text-gray-600">Created</dt>
                <dd className="mt-1 text-sm font-medium text-gray-900">
                  {new Date(currentClassroom.created_at).toLocaleDateString()}
                </dd>
              </div>
            </dl>
          </div>

          {/* Quick actions */}
          <div className="rounded-lg bg-white p-6 shadow">
            <h3 className="text-sm font-semibold text-gray-900">Quick Actions</h3>
            <div className="mt-4 space-y-2">
              <button className="flex w-full items-center space-x-2 rounded-lg border border-gray-200 p-3 text-sm hover:bg-gray-50">
                <svg
                  className="h-5 w-5 text-gray-600"
                  fill="none"
                  viewBox="0 0 24 24"
                  stroke="currentColor"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth={2}
                    d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"
                  />
                </svg>
                <span>View Assignments</span>
              </button>
              <button className="flex w-full items-center space-x-2 rounded-lg border border-gray-200 p-3 text-sm hover:bg-gray-50">
                <svg
                  className="h-5 w-5 text-gray-600"
                  fill="none"
                  viewBox="0 0 24 24"
                  stroke="currentColor"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth={2}
                    d="M3 7v10a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2h-6l-2-2H5a2 2 0 00-2 2z"
                  />
                </svg>
                <span>Browse Resources</span>
              </button>
              <button className="flex w-full items-center space-x-2 rounded-lg border border-gray-200 p-3 text-sm hover:bg-gray-50">
                <svg
                  className="h-5 w-5 text-gray-600"
                  fill="none"
                  viewBox="0 0 24 24"
                  stroke="currentColor"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth={2}
                    d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"
                  />
                </svg>
                <span>View Analytics</span>
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

export default ClassroomDetail;
