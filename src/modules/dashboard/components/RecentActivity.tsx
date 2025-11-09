interface Activity {
  id: number;
  type: 'assignment' | 'grade' | 'announcement' | 'resource';
  title: string;
  description: string;
  timestamp: string;
  icon: React.ReactNode;
}

interface RecentActivityProps {
  activities: Activity[];
}

function RecentActivity({ activities }: RecentActivityProps) {
  const getTypeColor = (type: Activity['type']) => {
    switch (type) {
      case 'assignment':
        return 'bg-blue-100 text-blue-600';
      case 'grade':
        return 'bg-green-100 text-green-600';
      case 'announcement':
        return 'bg-purple-100 text-purple-600';
      case 'resource':
        return 'bg-orange-100 text-orange-600';
      default:
        return 'bg-gray-100 text-gray-600';
    }
  };

  return (
    <div className="card">
      <h2 className="mb-4 text-xl font-semibold text-gray-900">Recent Activity</h2>
      <div className="space-y-4">
        {activities.length === 0 ? (
          <p className="py-8 text-center text-gray-500">No recent activity</p>
        ) : (
          activities.map((activity) => (
            <div
              key={activity.id}
              className="flex items-start space-x-3 rounded-lg p-3 transition-colors hover:bg-gray-50"
            >
              <div
                className={`flex-shrink-0 rounded-lg p-2 ${getTypeColor(activity.type)}`}
              >
                {activity.icon}
              </div>
              <div className="min-w-0 flex-1">
                <p className="text-sm font-medium text-gray-900">{activity.title}</p>
                <p className="mt-1 text-sm text-gray-600">{activity.description}</p>
                <p className="mt-1 text-xs text-gray-500">{activity.timestamp}</p>
              </div>
            </div>
          ))
        )}
      </div>
    </div>
  );
}

export default RecentActivity;
