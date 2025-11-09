import { Link } from 'react-router-dom';

import type { Assignment } from '@/store/slices/assignmentSlice';

interface AssignmentCardProps {
  assignment: Assignment;
}

function AssignmentCard({ assignment }: AssignmentCardProps) {
  const dueDate = new Date(assignment.due_date);
  const now = new Date();
  const isOverdue = dueDate < now && assignment.status === 'published';
  const daysUntilDue = Math.ceil(
    (dueDate.getTime() - now.getTime()) / (1000 * 60 * 60 * 24)
  );

  return (
    <Link
      to={`/assignments/${assignment.id}`}
      className="block rounded-lg border border-gray-200 bg-white p-6 shadow-sm transition-all hover:shadow-md"
    >
      <div className="flex items-start justify-between">
        <div className="flex-1">
          <h3 className="text-lg font-semibold text-gray-900">{assignment.title}</h3>
          <p className="mt-1 text-sm text-gray-600">{assignment.classroom_name}</p>
        </div>
        <span
          className={`rounded-full px-3 py-1 text-xs font-medium ${
            assignment.status === 'published'
              ? 'bg-green-100 text-green-800'
              : assignment.status === 'closed'
                ? 'bg-gray-100 text-gray-800'
                : 'bg-yellow-100 text-yellow-800'
          }`}
        >
          {assignment.status.charAt(0).toUpperCase() + assignment.status.slice(1)}
        </span>
      </div>

      {assignment.description && (
        <p className="mt-3 line-clamp-2 text-sm text-gray-700">
          {assignment.description}
        </p>
      )}

      <div className="mt-4 flex items-center justify-between border-t border-gray-100 pt-4">
        <div className="flex items-center space-x-4 text-sm">
          <div className="flex items-center text-gray-600">
            <svg
              className="mr-1.5 h-4 w-4"
              fill="none"
              viewBox="0 0 24 24"
              stroke="currentColor"
            >
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"
              />
            </svg>
            <span className={isOverdue ? 'font-medium text-red-600' : ''}>
              {isOverdue ? 'Overdue' : dueDate.toLocaleDateString()}
            </span>
          </div>

          {!isOverdue && assignment.status === 'published' && daysUntilDue <= 7 && (
            <div className="flex items-center text-orange-600">
              <svg className="mr-1.5 h-4 w-4" fill="currentColor" viewBox="0 0 20 20">
                <path
                  fillRule="evenodd"
                  d="M10 18a8 8 0 100-16 8 8 0 000 16zm1-12a1 1 0 10-2 0v4a1 1 0 00.293.707l2.828 2.829a1 1 0 101.415-1.415L11 9.586V6z"
                  clipRule="evenodd"
                />
              </svg>
              <span>
                Due in {daysUntilDue} {daysUntilDue === 1 ? 'day' : 'days'}
              </span>
            </div>
          )}
        </div>

        <div className="flex items-center space-x-2 text-sm font-medium text-primary-600">
          <svg
            className="h-4 w-4"
            fill="none"
            viewBox="0 0 24 24"
            stroke="currentColor"
          >
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeWidth={2}
              d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"
            />
          </svg>
          <span>{assignment.total_points} points</span>
        </div>
      </div>

      {assignment.attachment_url && (
        <div className="mt-3 flex items-center text-sm text-gray-600">
          <svg
            className="mr-1.5 h-4 w-4"
            fill="none"
            viewBox="0 0 24 24"
            stroke="currentColor"
          >
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeWidth={2}
              d="M15.172 7l-6.586 6.586a2 2 0 102.828 2.828l6.414-6.586a4 4 0 00-5.656-5.656l-6.415 6.585a6 6 0 108.486 8.486L20.5 13"
            />
          </svg>
          <span>Has attachment</span>
        </div>
      )}
    </Link>
  );
}

export default AssignmentCard;
