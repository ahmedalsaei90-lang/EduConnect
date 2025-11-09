import { useEffect } from 'react';
import { useNavigate, useParams } from 'react-router-dom';

import Button from '@/components/common/Button';
import LoadingSpinner from '@/components/common/LoadingSpinner';
import { useAppDispatch, useAppSelector } from '@/store';
import { fetchAssignmentById, fetchSubmissions } from '@/store/slices/assignmentSlice';

function AssignmentDetail() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const dispatch = useAppDispatch();
  const { currentAssignment, submissions, loading } = useAppSelector(
    (state) => state.assignment
  );
  const { user } = useAppSelector((state) => state.auth);

  useEffect(() => {
    if (id) {
      dispatch(fetchAssignmentById(id));
      dispatch(fetchSubmissions(id));
    }
  }, [dispatch, id]);

  if (loading && !currentAssignment) {
    return (
      <div className="flex min-h-[400px] items-center justify-center">
        <LoadingSpinner />
      </div>
    );
  }

  if (!currentAssignment) {
    return (
      <div className="rounded-lg bg-white p-8 text-center shadow">
        <h2 className="text-xl font-semibold text-gray-900">Assignment not found</h2>
        <Button
          variant="primary"
          onClick={() => navigate('/assignments')}
          className="mt-4"
        >
          Back to Assignments
        </Button>
      </div>
    );
  }

  const userSubmission = submissions.find((s) => s.student_id === user?.id);
  const isTeacher = true; // Simplified - would check actual role

  return (
    <div className="space-y-6">
      <div className="flex items-start justify-between">
        <div className="flex-1">
          <button
            onClick={() => navigate('/assignments')}
            className="mb-2 text-gray-400 hover:text-gray-600"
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
            {currentAssignment.title}
          </h1>
          <p className="mt-2 text-gray-600">{currentAssignment.classroom_name}</p>
        </div>
        {!userSubmission && currentAssignment.status === 'published' && !isTeacher && (
          <Button
            variant="primary"
            onClick={() => navigate(`/assignments/${id}/submit`)}
          >
            Submit Assignment
          </Button>
        )}
      </div>

      <div className="grid gap-6 lg:grid-cols-3">
        <div className="space-y-6 lg:col-span-2">
          <div className="rounded-lg bg-white p-6 shadow">
            <h2 className="text-lg font-semibold text-gray-900">Description</h2>
            <p className="mt-3 text-gray-700">
              {currentAssignment.description || 'No description provided.'}
            </p>
          </div>

          {isTeacher && (
            <div className="rounded-lg bg-white p-6 shadow">
              <h2 className="text-lg font-semibold text-gray-900">
                Submissions ({submissions.length})
              </h2>
              <div className="mt-4 space-y-2">
                {submissions.length === 0 ? (
                  <p className="text-sm text-gray-600">No submissions yet</p>
                ) : (
                  submissions.map((submission) => (
                    <div
                      key={submission.id}
                      className="flex items-center justify-between rounded-lg border border-gray-200 p-4"
                    >
                      <div>
                        <p className="font-medium text-gray-900">
                          {submission.student_email}
                        </p>
                        <p className="text-sm text-gray-600">
                          Submitted{' '}
                          {new Date(submission.submitted_at).toLocaleDateString()}
                        </p>
                      </div>
                      <div className="flex items-center space-x-3">
                        {submission.grade !== undefined && (
                          <span className="text-lg font-semibold text-primary-600">
                            {submission.grade}/{currentAssignment.total_points}
                          </span>
                        )}
                        <span
                          className={`rounded-full px-3 py-1 text-xs font-medium ${
                            submission.status === 'graded'
                              ? 'bg-green-100 text-green-800'
                              : 'bg-yellow-100 text-yellow-800'
                          }`}
                        >
                          {submission.status}
                        </span>
                      </div>
                    </div>
                  ))
                )}
              </div>
            </div>
          )}

          {userSubmission && (
            <div className="rounded-lg bg-white p-6 shadow">
              <h2 className="text-lg font-semibold text-gray-900">Your Submission</h2>
              <div className="mt-4 space-y-3">
                <p className="text-sm text-gray-700">{userSubmission.content}</p>
                {userSubmission.grade !== undefined && (
                  <div className="rounded-lg bg-primary-50 p-4">
                    <div className="flex items-center justify-between">
                      <span className="font-medium text-gray-900">Grade</span>
                      <span className="text-2xl font-bold text-primary-600">
                        {userSubmission.grade}/{currentAssignment.total_points}
                      </span>
                    </div>
                    {userSubmission.feedback && (
                      <p className="mt-2 text-sm text-gray-700">
                        {userSubmission.feedback}
                      </p>
                    )}
                  </div>
                )}
              </div>
            </div>
          )}
        </div>

        <div className="space-y-6">
          <div className="rounded-lg bg-white p-6 shadow">
            <h3 className="text-sm font-semibold text-gray-900">Assignment Info</h3>
            <dl className="mt-4 space-y-3">
              <div>
                <dt className="text-xs text-gray-600">Due Date</dt>
                <dd className="mt-1 text-sm font-medium text-gray-900">
                  {new Date(currentAssignment.due_date).toLocaleString()}
                </dd>
              </div>
              <div>
                <dt className="text-xs text-gray-600">Total Points</dt>
                <dd className="mt-1 text-sm font-medium text-gray-900">
                  {currentAssignment.total_points}
                </dd>
              </div>
              <div>
                <dt className="text-xs text-gray-600">Status</dt>
                <dd className="mt-1">
                  <span
                    className={`inline-flex rounded-full px-2 py-1 text-xs font-medium ${
                      currentAssignment.status === 'published'
                        ? 'bg-green-100 text-green-800'
                        : 'bg-gray-100 text-gray-800'
                    }`}
                  >
                    {currentAssignment.status}
                  </span>
                </dd>
              </div>
            </dl>
          </div>
        </div>
      </div>
    </div>
  );
}

export default AssignmentDetail;
