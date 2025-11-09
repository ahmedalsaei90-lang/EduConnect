import { Link } from 'react-router-dom';

import type { Classroom } from '@/store/slices/classroomSlice';

interface ClassroomCardProps {
  classroom: Classroom;
}

function ClassroomCard({ classroom }: ClassroomCardProps) {
  return (
    <Link
      to={`/classroom/${classroom.id}`}
      className="block rounded-lg border border-gray-200 bg-white p-6 shadow-sm transition-all hover:shadow-md"
    >
      <div className="flex items-start justify-between">
        <div className="flex-1">
          <h3 className="text-lg font-semibold text-gray-900">{classroom.name}</h3>
          <p className="mt-1 text-sm text-gray-600">{classroom.subject}</p>
        </div>
        <div
          className={`rounded-full px-3 py-1 text-xs font-medium ${
            classroom.is_active
              ? 'bg-green-100 text-green-800'
              : 'bg-gray-100 text-gray-800'
          }`}
        >
          {classroom.is_active ? 'Active' : 'Inactive'}
        </div>
      </div>

      {classroom.description && (
        <p className="mt-3 line-clamp-2 text-sm text-gray-700">
          {classroom.description}
        </p>
      )}

      <div className="mt-4 flex items-center justify-between border-t border-gray-100 pt-4">
        <div className="flex items-center space-x-4 text-sm text-gray-600">
          <div className="flex items-center">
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
                d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"
              />
            </svg>
            <span>{classroom.teacher_name || 'Teacher'}</span>
          </div>

          {classroom.participant_count !== undefined && (
            <div className="flex items-center">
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
                  d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"
                />
              </svg>
              <span>{classroom.participant_count} participants</span>
            </div>
          )}
        </div>

        <div className="text-sm font-medium text-primary-600">
          Grade {classroom.grade_level}
        </div>
      </div>

      {classroom.schedule && classroom.schedule.length > 0 && (
        <div className="mt-3 flex flex-wrap gap-2">
          {classroom.schedule.slice(0, 3).map((schedule, index) => (
            <span
              key={index}
              className="inline-flex items-center rounded-md bg-blue-50 px-2 py-1 text-xs text-blue-700"
            >
              {schedule.day} {schedule.start_time}
            </span>
          ))}
          {classroom.schedule.length > 3 && (
            <span className="inline-flex items-center text-xs text-gray-500">
              +{classroom.schedule.length - 3} more
            </span>
          )}
        </div>
      )}
    </Link>
  );
}

export default ClassroomCard;
