import { Link } from 'react-router-dom';

interface QuickAccessCardProps {
  title: string;
  description: string;
  icon: React.ReactNode;
  link: string;
  color?: 'blue' | 'green' | 'purple' | 'orange' | 'pink' | 'indigo';
}

function QuickAccessCard({
  title,
  description,
  icon,
  link,
  color = 'blue',
}: QuickAccessCardProps) {
  const colorClasses = {
    blue: 'bg-blue-500 hover:bg-blue-600',
    green: 'bg-green-500 hover:bg-green-600',
    purple: 'bg-purple-500 hover:bg-purple-600',
    orange: 'bg-orange-500 hover:bg-orange-600',
    pink: 'bg-pink-500 hover:bg-pink-600',
    indigo: 'bg-indigo-500 hover:bg-indigo-600',
  };

  return (
    <Link
      to={link}
      className="card group transform cursor-pointer transition-all hover:-translate-y-1 hover:shadow-lg"
    >
      <div className="flex items-start space-x-4">
        <div
          className={`rounded-lg p-3 ${colorClasses[color]} text-white transition-transform group-hover:scale-110`}
        >
          {icon}
        </div>
        <div className="flex-1">
          <h3 className="text-lg font-semibold text-gray-900 transition-colors group-hover:text-primary-600">
            {title}
          </h3>
          <p className="mt-1 text-sm text-gray-600">{description}</p>
          <span className="mt-2 inline-flex items-center text-sm font-medium text-primary-600 group-hover:text-primary-700">
            Access now
            <svg
              className="ml-1 h-4 w-4 transform transition-transform group-hover:translate-x-1"
              fill="none"
              viewBox="0 0 24 24"
              stroke="currentColor"
            >
              <path
                strokeLinecap="round"
                strokeLinejoin="round"
                strokeWidth={2}
                d="M9 5l7 7-7 7"
              />
            </svg>
          </span>
        </div>
      </div>
    </Link>
  );
}

export default QuickAccessCard;
